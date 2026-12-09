import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:hibira_chat/hibira_chat.dart';

/// The name of the [index]th published track of [kind]: `mic`, `cam`,
/// `mic2`, ...
String callTrackName(String kind, int index) =>
    (kind == 'audio' ? 'mic' : 'cam') + (index > 0 ? '${index + 1}' : '');

/// The user in a voice or video call of a Hibira Chat API conversation.
///
/// The Chat API keeps who is in the call and relays every request to the
/// media servers; a session publishes the microphone and (with video) the
/// front camera, and receives the other participants' tracks as they come
/// and go. Show their video with [remoteStreams] in an `RTCVideoView`; their
/// audio plays by itself. It is a [ChangeNotifier]: rebuild on changes.
///
/// ```dart
/// final call = await CallSession.start(chat, 'trip-1', video: true);
/// await call.setMuted(true);
/// await call.leave();
/// ```
class CallSession extends ChangeNotifier {
  CallSession._(
    this._client,
    this.conversationId,
    CallJoin joined,
    this._me, {
    required bool audio,
    required bool video,
  }) : callId = joined.call.id,
       _call = joined.call,
       _iceServers = joined.iceServers,
       _heartbeat = joined.heartbeatSeconds < 5 ? 5 : joined.heartbeatSeconds,
       _wantAudio = audio,
       _wantVideo = video,
       _videoMuted = !video;

  /// Joins a call (the user must be a member of the conversation) and
  /// publishes the microphone and, with [video], the camera. [video] null
  /// follows the call's own setting.
  static Future<CallSession> join(
    ChatClient client,
    String conversationId,
    String callId, {
    bool? video,
    bool audio = true,
  }) async {
    final me = await client.currentUser();
    final joined = await client.joinCall(conversationId, callId);
    final s = CallSession._(
      client,
      conversationId,
      joined,
      me,
      audio: audio,
      video: (video ?? joined.call.video) && joined.video,
    );
    try {
      await s._begin();
    } catch (_) {
      await s.leave();
      rethrow;
    }
    return s;
  }

  /// Starts a call in a conversation (it rings the other members), or
  /// joins the one in progress.
  static Future<CallSession> start(
    ChatClient client,
    String conversationId, {
    bool video = false,
    Map<String, Object?>? metadata,
  }) async {
    final (call, _) = await client.startCall(
      conversationId,
      video: video,
      metadata: metadata,
    );
    return join(client, conversationId, call.id, video: video);
  }

  final ChatClient _client;
  final String _me;
  final List<IceServer> _iceServers;
  final int _heartbeat;
  final bool _wantAudio;
  final bool _wantVideo;

  final String conversationId;
  final String callId;

  Call _call;
  bool _ended = false;
  bool _audioMuted = false;
  bool _videoMuted;
  MediaStream? _localStream;
  RTCPeerConnection? _pc;
  final _remoteStreams = <String, MediaStream>{};
  final _subscribed = <String, String>{}; // "user/track" → mid
  final _byMid = <String, String>{}; // mid → user
  StreamSubscription<CallEvent>? _events;
  Timer? _beat;
  Future<void> _queue = Future.value();

  /// The call as last heard: its participants, their tracks and mute state.
  Call get call => _call;

  /// The participants, the user included.
  List<CallParticipant> get participants => _call.participants;

  /// True once the call ended or the user left.
  bool get ended => _ended;
  bool get audioMuted => _audioMuted;
  bool get videoMuted => _videoMuted;

  /// The microphone and camera, to show the user's own picture.
  MediaStream? get localStream => _localStream;

  /// The other participants' video (and audio), by user ID.
  Map<String, MediaStream> get remoteStreams =>
      Map.unmodifiable(_remoteStreams);

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    if (!_ended) unawaited(leave());
    super.dispose();
  }

  // ---- controls -------------------------------------------------------------

  /// Mutes or unmutes the microphone, and shows it to the others.
  Future<void> setMuted(bool muted) async {
    _audioMuted = muted;
    for (final t in _localStream?.getAudioTracks() ?? const []) {
      t.enabled = !muted;
    }
    _emit();
    await _sendState(audio: muted);
  }

  /// Turns the camera picture on or off, and shows it to the others.
  Future<void> setCamera(bool on) async {
    _videoMuted = !on;
    for (final t in _localStream?.getVideoTracks() ?? const []) {
      t.enabled = on;
    }
    _emit();
    await _sendState(video: !on);
  }

  /// Switches between the front and back camera.
  Future<void> switchCamera() async {
    final tracks = _localStream?.getVideoTracks() ?? const [];
    if (tracks.isNotEmpty) await Helper.switchCamera(tracks.first);
  }

  /// Leaves the call; it ends when fewer than two are left.
  Future<void> leave() async {
    if (_ended) return;
    await _finish(null);
    try {
      await _client.leaveCall(conversationId, callId);
    } catch (_) {}
  }

  // ---- setup ----------------------------------------------------------------

  Future<void> _begin() async {
    final pc = await createPeerConnection({
      'iceServers': [for (final s in _iceServers) s.toJson()],
      'bundlePolicy': 'max-bundle',
      'sdpSemantics': 'unified-plan',
    });
    _pc = pc;
    pc.onTrack = _onTrack;
    await _serial(() async {
      await _publish(pc);
      await _subscribe(pc);
    });
    _listen();
  }

  Future<void> _publish(RTCPeerConnection pc) async {
    if (!_wantAudio && !_wantVideo) return;
    final stream = await navigator.mediaDevices.getUserMedia({
      'audio': _wantAudio,
      'video': _wantVideo ? {'facingMode': 'user'} : false,
    });
    _localStream = stream;
    final tracks = stream.getTracks();
    if (tracks.isEmpty) return;
    final added = <String, (String, String)>{}; // transceiverId → (name, kind)
    final count = {'audio': 0, 'video': 0};
    for (final t in tracks) {
      final kind = t.kind == 'audio' ? 'audio' : 'video';
      final tr = await pc.addTransceiver(
        track: t,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.SendOnly),
      );
      final n = count[kind]!;
      count[kind] = n + 1;
      added[tr.transceiverId] = (callTrackName(kind, n), kind);
    }
    final offer = await pc.createOffer();
    await pc.setLocalDescription(offer);
    // The mids are known once the offer is set.
    final requests = <CallTrackRequest>[];
    for (final tr in await pc.getTransceivers()) {
      final a = added[tr.transceiverId];
      if (a == null) continue;
      requests.add(CallTrackRequest.local(mid: tr.mid, name: a.$1, kind: a.$2));
    }
    final local = await pc.getLocalDescription();
    final res = await _client.callTracks(
      conversationId,
      callId,
      requests,
      offer: SessionDescription('offer', local?.sdp ?? offer.sdp ?? ''),
    );
    final sd = res.sessionDescription;
    if (sd == null) throw ChatException(0, 'the media server sent no answer');
    await pc.setRemoteDescription(RTCSessionDescription(sd.sdp, 'answer'));
  }

  Future<void> _onTrack(RTCTrackEvent e) async {
    final mid = e.transceiver?.mid;
    final user = mid == null ? null : _byMid[mid];
    if (user == null || e.track.kind != 'video') return;
    var s = e.streams.isNotEmpty ? e.streams.first : null;
    if (s == null) {
      s = await createLocalMediaStream('hibira-$user');
      await s.addTrack(e.track);
    }
    _remoteStreams[user] = s;
    _emit();
  }

  // ---- following the call ---------------------------------------------------

  Future<void> _serial(Future<void> Function() fn) {
    final next = _queue.then((_) => fn(), onError: (_) => fn());
    _queue = next.catchError((_) {});
    return next;
  }

  void _listen() {
    _events = _client.callEvents.listen((e) {
      if (e.call.id != callId) return;
      if (e.action == 'ended' || e.call.isEnded) {
        unawaited(_finish(e.call));
      } else {
        _update(e.call);
      }
    });
    _beat = Timer.periodic(Duration(seconds: _heartbeat), (_) async {
      if (_ended) return;
      try {
        final c = await _client.callHeartbeat(conversationId, callId);
        if (c != null) _update(c);
      } on ChatException catch (e) {
        if (e.status == 404 || e.status == 409) await _finish(null);
      }
    });
  }

  void _update(Call next) {
    if (next.id != callId || _ended) return;
    _call = next;
    _emit();
    unawaited(
      _serial(() async {
        final pc = _pc;
        if (pc == null || _ended) return;
        await _dropGone();
        await _subscribe(pc);
      }).catchError((_) {}),
    );
  }

  Future<void> _subscribe(RTCPeerConnection pc) async {
    final want = <CallTrackRequest>[
      for (final p in _call.participants)
        if (p.userId != _me)
          for (final t in p.tracks)
            if (!_subscribed.containsKey('${p.userId}/${t.name}'))
              CallTrackRequest.remote(publisher: p.userId, name: t.name),
    ];
    if (want.isEmpty) return;
    final res = await _client.callTracks(conversationId, callId, want);
    for (final t in res.tracks) {
      final mid = t.mid, user = t.publisher, name = t.name;
      if (t.errorCode != null || mid == null || user == null || name == null) {
        continue;
      }
      _subscribed['$user/$name'] = mid;
      _byMid[mid] = user;
    }
    final sd = res.sessionDescription;
    if (res.requiresImmediateRenegotiation && sd != null) {
      await pc.setRemoteDescription(RTCSessionDescription(sd.sdp, 'offer'));
      final answer = await pc.createAnswer();
      await pc.setLocalDescription(answer);
      await _client.renegotiate(
        conversationId,
        callId,
        SessionDescription('answer', answer.sdp ?? ''),
      );
    }
  }

  Future<void> _dropGone() async {
    final present = {
      for (final p in _call.participants)
        p.userId: {for (final t in p.tracks) t.name},
    };
    final mids = <String>[];
    _subscribed.removeWhere((key, mid) {
      final i = key.indexOf('/');
      final user = key.substring(0, i), name = key.substring(i + 1);
      if (present[user]?.contains(name) ?? false) return false;
      mids.add(mid);
      _byMid.remove(mid);
      if (!present.containsKey(user)) _remoteStreams.remove(user);
      return true;
    });
    if (mids.isEmpty) return;
    _emit();
    try {
      await _client.closeCallTracks(conversationId, callId, mids);
    } catch (_) {}
  }

  Future<void> _sendState({bool? audio, bool? video}) async {
    if (_ended) return;
    try {
      final c = await _client.callState(
        conversationId,
        callId,
        audioMuted: audio,
        videoMuted: video,
      );
      if (c != null) _update(c);
    } catch (_) {}
  }

  Future<void> _finish(Call? last) async {
    if (_ended) return;
    _ended = true;
    if (last != null) _call = last;
    _beat?.cancel();
    await _events?.cancel();
    for (final t in _localStream?.getTracks() ?? const <MediaStreamTrack>[]) {
      await t.stop();
    }
    await _localStream?.dispose();
    await _pc?.close();
    _pc = null;
    _remoteStreams.clear();
    _emit();
  }
}
