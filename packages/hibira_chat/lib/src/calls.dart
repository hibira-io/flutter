import 'dart:async';

import 'client.dart';

Map<String, Object?> _map(Object? v) =>
    v is Map ? v.cast<String, Object?>() : const {};
List<Object?> _list(Object? v) => v is List ? v : const [];
String? _str(Object? v) {
  if (v == null) return null;
  final s = '$v';
  return s.isEmpty ? null : s;
}

/// A track a call participant publishes (`mic`, `cam`, ...); [kind] is
/// "audio", "video" or "screen".
class CallTrack {
  const CallTrack({required this.name, required this.kind});

  factory CallTrack.fromJson(Map<String, Object?> j) =>
      CallTrack(name: '${j['name'] ?? ''}', kind: _str(j['kind']) ?? 'audio');

  final String name;
  final String kind;
}

/// Someone in a call.
class CallParticipant {
  const CallParticipant({
    required this.userId,
    this.joinedAt,
    this.seenAt,
    this.tracks = const [],
    this.audioMuted = false,
    this.videoMuted = false,
  });

  factory CallParticipant.fromJson(Map<String, Object?> j) => CallParticipant(
    userId: '${j['user_id'] ?? ''}',
    joinedAt: _str(j['joined_at']),
    seenAt: _str(j['seen_at']),
    tracks: [for (final t in _list(j['tracks'])) CallTrack.fromJson(_map(t))],
    audioMuted: j['audio_muted'] == true,
    videoMuted: j['video_muted'] == true,
  );

  final String userId;
  final String? joinedAt;
  final String? seenAt;
  final List<CallTrack> tracks;
  final bool audioMuted;
  final bool videoMuted;
}

/// A voice or video call in a conversation.
class Call {
  const Call({
    required this.id,
    required this.conversationId,
    required this.startedBy,
    this.video = false,
    this.createdAt,
    this.answeredAt,
    this.participants = const [],
    this.declined = const [],
    this.metadata = const {},
    this.endedAt,
    this.endReason,
  });

  factory Call.fromJson(Map<String, Object?> j) => Call(
    id: '${j['id'] ?? ''}',
    conversationId: '${j['conversation_id'] ?? ''}',
    startedBy: '${j['started_by'] ?? ''}',
    video: j['video'] == true,
    createdAt: _str(j['created_at']),
    answeredAt: _str(j['answered_at']),
    participants: [
      for (final p in _list(j['participants']))
        CallParticipant.fromJson(_map(p)),
    ],
    declined: [for (final d in _list(j['declined'])) '$d'],
    metadata: _map(j['metadata']),
    endedAt: _str(j['ended_at']),
    endReason: _str(j['end_reason']),
  );

  final String id;
  final String conversationId;
  final String startedBy;
  final bool video;
  final String? createdAt;
  final String? answeredAt;
  final List<CallParticipant> participants;
  final List<String> declined;
  final Map<String, Object?> metadata;
  final String? endedAt;

  /// "ended", "missed", "declined", "server" or "limit" once the call is
  /// over.
  final String? endReason;

  bool get isEnded => endedAt != null;

  /// True when [userId] is in the call now.
  bool has(String userId) => participants.any((p) => p.userId == userId);
}

/// A `chat.call` event: [action] is "started", "joined", "left",
/// "declined", "tracks", "state" or "ended".
class CallEvent {
  const CallEvent({
    required this.action,
    required this.conversationId,
    required this.call,
    this.userId,
  });

  /// Parses the decoded data of a `chat.call` event; null when it has no
  /// call.
  static CallEvent? parse(Object? data) {
    final d = _map(data);
    final c = _map(d['call']);
    if (c.isEmpty) return null;
    final call = Call.fromJson(c);
    return CallEvent(
      action: '${d['action'] ?? ''}',
      conversationId: _str(d['conversation_id']) ?? call.conversationId,
      userId: _str(d['user_id']),
      call: call,
    );
  }

  final String action;
  final String conversationId;
  final String? userId;
  final Call call;
}

/// An SDP offer or answer; [type] is "offer" or "answer".
class SessionDescription {
  const SessionDescription(this.type, this.sdp);

  static SessionDescription? fromJson(Map<String, Object?> j) {
    final sdp = _str(j['sdp']);
    return sdp == null ? null : SessionDescription('${j['type'] ?? ''}', sdp);
  }

  final String type;
  final String sdp;

  Map<String, Object?> toJson() => {'type': type, 'sdp': sdp};
}

/// A STUN or TURN server for the call's peer connection.
class IceServer {
  const IceServer({required this.urls, this.username, this.credential});

  factory IceServer.fromJson(Map<String, Object?> j) => IceServer(
    urls: [for (final u in _list(j['urls'])) '$u'],
    username: _str(j['username']),
    credential: _str(j['credential']),
  );

  final List<String> urls;
  final String? username;
  final String? credential;

  /// As flutter_webrtc and the browser take it.
  Map<String, Object?> toJson() => {
    'urls': urls,
    if (username != null) 'username': username,
    if (credential != null) 'credential': credential,
  };
}

/// The answer to [ChatClient.joinCall].
class CallJoin {
  const CallJoin({
    required this.call,
    required this.iceServers,
    required this.heartbeatSeconds,
    required this.video,
  });

  final Call call;
  final List<IceServer> iceServers;
  final int heartbeatSeconds;

  /// False when the app turned video off.
  final bool video;
}

/// A track to publish ([CallTrackRequest.local], with its transceiver mid)
/// or to receive ([CallTrackRequest.remote], by publisher and name).
class CallTrackRequest {
  const CallTrackRequest.local({
    required String this.mid,
    required this.name,
    required String this.kind,
  }) : location = 'local',
       publisher = null;

  const CallTrackRequest.remote({
    required String this.publisher,
    required this.name,
  }) : location = 'remote',
       mid = null,
       kind = null;

  final String location;
  final String name;
  final String? mid;
  final String? kind;
  final String? publisher;

  Map<String, Object?> toJson() => {
    'location': location,
    'name': name,
    if (mid != null) 'mid': mid,
    if (kind != null) 'kind': kind,
    if (publisher != null) 'publisher': publisher,
  };
}

/// One track in a [CallTracksAnswer].
class CallTrackAnswer {
  const CallTrackAnswer({this.mid, this.name, this.publisher, this.errorCode});

  final String? mid;
  final String? name;
  final String? publisher;
  final String? errorCode;
}

/// The media servers' answer to a tracks request.
class CallTracksAnswer {
  const CallTracksAnswer({
    this.sessionDescription,
    this.requiresImmediateRenegotiation = false,
    this.tracks = const [],
  });

  factory CallTracksAnswer.fromJson(Map<String, Object?> j) => CallTracksAnswer(
    sessionDescription: SessionDescription.fromJson(
      _map(j['session_description']),
    ),
    requiresImmediateRenegotiation:
        j['requires_immediate_renegotiation'] == true,
    tracks: [
      for (final t in _list(j['tracks']))
        CallTrackAnswer(
          mid: _str(_map(t)['mid']),
          name: _str(_map(t)['name']),
          publisher: _str(_map(t)['publisher']),
          errorCode: _str(_map(t)['error_code']),
        ),
    ],
  );

  final SessionDescription? sessionDescription;
  final bool requiresImmediateRenegotiation;
  final List<CallTrackAnswer> tracks;
}

/// The call ringing for the user right now: started by someone else and
/// not yet joined, declined or ended. Listen to [changes] (or read
/// [ringing]) to show an answer / decline screen; [dispose] when done.
class IncomingCalls {
  IncomingCalls(this._client) {
    _sub = _client.callEvents.listen(apply);
  }

  final ChatClient _client;
  late final StreamSubscription<CallEvent> _sub;
  final _changes = StreamController<Call?>.broadcast(sync: true);
  Call? _ringing;

  /// The call ringing now, or null.
  Call? get ringing => _ringing;

  /// Each change of [ringing].
  Stream<Call?> get changes => _changes.stream;

  /// Declines the ringing call.
  Future<void> decline() async {
    final c = _ringing;
    if (c == null) return;
    _set(null);
    await _client.declineCall(c.conversationId, c.id);
  }

  /// Forgets the ringing call (for example after joining it).
  void dismiss() => _set(null);

  void dispose() {
    _sub.cancel();
    _changes.close();
  }

  void _set(Call? c) {
    _ringing = c;
    if (!_changes.isClosed) _changes.add(c);
  }

  /// Applies one `chat.call` event (exposed for tests and custom feeds).
  void apply(CallEvent e) {
    final me = _client.userId;
    final c = e.call;
    if (e.action == 'started' && c.startedBy != me && !c.has(me)) {
      _set(c);
      return;
    }
    if (_ringing?.id != c.id) return;
    final over =
        e.action == 'ended' ||
        c.isEnded ||
        c.has(me) ||
        c.declined.contains(me);
    _set(over ? null : c);
  }
}
