import 'dart:convert';

import 'package:hibira_chat/hibira_chat.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

String jwt(String sub) {
  String b64(String s) => base64Url.encode(utf8.encode(s)).replaceAll('=', '');
  final e = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
  return '${b64('{"alg":"HS256"}')}.${b64('{"sub":"$sub","exp":$e}')}.sig';
}

const call =
    '{"id":"call1","conversation_id":"c","started_by":"ann","video":true,'
    '"participants":[{"user_id":"ann","tracks":[{"name":"mic","kind":"audio"}],'
    '"audio_muted":true}]}';

void main() {
  test('starts and joins a call', () async {
    final seen = <http.Request>[];
    final client = ChatClient(
      appId: 'a',
      token: () async => jwt('ann'),
      host: 'https://chat.test',
      httpClient: MockClient((req) async {
        seen.add(req);
        if (req.url.path.endsWith('/join')) {
          return http.Response(
            '{"call":$call,"ice_servers":[{"urls":["stun:stun.example:3478"]}],'
            '"heartbeat_seconds":20,"video":true}',
            200,
          );
        }
        return http.Response('{"call":$call,"created":true}', 201);
      }),
    );
    final (started, created) = await client.startCall('c', video: true);
    expect(created, isTrue);
    expect(started.participants.single.tracks.single.name, 'mic');
    expect(started.participants.single.audioMuted, isTrue);
    final joined = await client.joinCall('c', 'call1');
    expect(joined.iceServers.single.urls, ['stun:stun.example:3478']);
    expect(joined.heartbeatSeconds, 20);
    expect(seen.map((r) => '${r.method} ${r.url.path}'), [
      'POST /apps/a/chat/me/conversations/c/calls',
      'POST /apps/a/chat/me/conversations/c/calls/call1/join',
    ]);
    expect(jsonDecode(seen.first.body), {'video': true});
  });

  test('sends track requests', () async {
    late http.Request seen;
    final client = ChatClient(
      appId: 'a',
      token: () async => jwt('bob'),
      host: 'https://chat.test',
      httpClient: MockClient((req) async {
        seen = req;
        return http.Response(
          '{"session_description":{"type":"offer","sdp":"x"},'
          '"requires_immediate_renegotiation":true,'
          '"tracks":[{"mid":"2","publisher":"ann","name":"cam"}]}',
          200,
        );
      }),
    );
    final res = await client.callTracks('c', 'call1', [
      const CallTrackRequest.remote(publisher: 'ann', name: 'cam'),
    ]);
    expect(res.requiresImmediateRenegotiation, isTrue);
    expect(res.tracks.single.mid, '2');
    expect(res.sessionDescription?.type, 'offer');
    expect(jsonDecode(seen.body), {
      'tracks': [
        {'location': 'remote', 'name': 'cam', 'publisher': 'ann'},
      ],
    });
  });

  test('rings until answered', () async {
    final client = ChatClient(
      appId: 'a',
      token: () async => jwt('bob'),
      host: 'https://chat.test',
      httpClient: MockClient((req) async => http.Response('{}', 200)),
    );
    await client.currentUser();
    final incoming = client.incomingCalls();
    final events = <CallEvent>[];
    client.callEvents.listen(events.add);
    expect(
      client.handleEvent(
        'chat.call',
        '{"conversation_id":"c","action":"started","user_id":"ann","call":$call}',
      ),
      isTrue,
    );
    expect(events.single.action, 'started');
    expect(incoming.ringing?.id, 'call1');
    final c = Call.fromJson(jsonDecode(call) as Map<String, Object?>);
    incoming.apply(
      CallEvent(
        action: 'joined',
        conversationId: 'c',
        userId: 'bob',
        call: Call(
          id: c.id,
          conversationId: c.conversationId,
          startedBy: c.startedBy,
          participants: [
            ...c.participants,
            const CallParticipant(userId: 'bob'),
          ],
        ),
      ),
    );
    expect(incoming.ringing, isNull);
    incoming.dispose();
  });
}
