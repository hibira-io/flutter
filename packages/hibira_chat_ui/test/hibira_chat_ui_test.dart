import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibira_chat_ui/hibira_chat_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String jwt(String sub) {
  String b64(String s) => base64Url.encode(utf8.encode(s)).replaceAll('=', '');
  final e = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
  return '${b64('{"alg":"HS256"}')}.${b64('{"sub":"$sub","exp":$e}')}.sig';
}

String at(int min) => DateTime.utc(
  2026,
  12,
  9,
  4,
  min,
).toIso8601String().replaceFirst('.000', '.123456789');

Map<String, Object?> msgJson(
  int seq,
  String? sender,
  String text, {
  int? min,
}) => {
  'id': 'id$seq',
  'seq': seq,
  'sender': ?sender,
  'kind': 'text',
  'text': text,
  'created_at': at(min ?? seq),
};

Message msg(int seq, String? sender, String text, {int? min}) =>
    Message.fromJson(msgJson(seq, sender, text, min: min));

void main() {
  test('every language has every string', () {
    final keys = ChatStrings.english.copyWith().toString();
    expect(keys, isNotEmpty);
    for (final s in ChatStrings.all.values) {
      for (final v in [
        s.send,
        s.placeholder,
        s.typingOne,
        s.reported,
        s.closed,
      ]) {
        expect(v, isNotEmpty);
      }
    }
    expect(ChatStrings.forLocale('zh-Hant-HK').send, '傳送');
    expect(ChatStrings.forLocale('zh').send, '发送');
    expect(ChatStrings.forLocale('ja-JP').send, '送信');
    expect(ChatStrings.forLocale('de').send, 'Send');
    final tw = ChatStrings.traditionalChinese;
    expect(tw.format(tw.typingOne, {'name': 'Ann'}), 'Ann 正在輸入…');
  });

  test('times, initials, titles and previews', () {
    final s = ChatStrings.english;
    final now = DateTime(2026, 12, 9, 15);
    expect(
      chatListTime(
        DateTime(2026, 12, 9, 9, 5).toUtc().toIso8601String(),
        s,
        now: now,
      ),
      '09:05',
    );
    expect(
      chatListTime(
        DateTime(2026, 12, 8, 9, 5).toUtc().toIso8601String(),
        s,
        now: now,
      ),
      'Yesterday',
    );
    expect(
      chatListTime(
        DateTime(2026, 11, 2, 9, 5).toUtc().toIso8601String(),
        s,
        now: now,
      ),
      '11/2',
    );
    expect(
      chatListTime(
        DateTime(2025, 11, 2, 9, 5).toUtc().toIso8601String(),
        s,
        now: now,
      ),
      '2025/11/2',
    );
    expect(
      parseChatTime('2026-12-09T04:05:03.123456789Z')!.toUtc().millisecond,
      123,
    );
    expect(chatInitials('Ann Lee'), 'AL');
    expect(chatInitials('bob'), 'BO');
    expect(chatInitials(''), '?');
    final names = {'bob': 'Bob', 'cy': 'Cy'};
    final c = Conversation.fromJson({
      'id': 'c',
      'members': [
        {'user_id': 'ann'},
        {'user_id': 'bob'},
        {'user_id': 'cy'},
      ],
    });
    expect(
      chatTitle(c, me: 'ann', displayName: (id) => names[id] ?? id),
      'Bob, Cy',
    );
    expect(
      chatPreview(msg(1, 'ann', 'hi\nthere'), s, me: 'ann'),
      'You: hi there',
    );
    final file = Message.fromJson({
      ...msgJson(2, 'bob', ''),
      'attachments': [
        {'id': 'f', 'name': 'a.png', 'content_type': 'image/png'},
      ],
    });
    expect(
      chatPreview(file, s, me: 'ann', displayName: (id) => names[id] ?? id),
      'Bob: 📎 a.png',
    );
    final gone = Message.fromJson({
      ...msgJson(3, 'bob', 'x'),
      'deleted_at': at(4),
    });
    expect(chatPreview(gone, s, me: 'ann'), s.deleted);
    final sys = Message.fromJson({
      ...msgJson(4, null, 'Bob joined'),
      'kind': 'system',
    });
    expect(chatPreview(sys, s, me: 'ann'), 'Bob joined');
  });

  test('rows newest first, with days and runs', () {
    final ms = [
      msg(1, 'bob', 'a', min: 0),
      msg(2, 'bob', 'b', min: 1),
      msg(3, 'ann', 'c', min: 2),
      msg(4, 'bob', 'd', min: 30),
    ];
    final rows = chatRows(
      ms,
      ChatStrings.english,
      now: DateTime.utc(2026, 12, 9, 4, 40),
    );
    expect(rows.map((r) => r.key), ['m-4', 'm-3', 'm-2', 'm-1', 'day-1']);
    final bySeq = {
      for (final r in rows.whereType<ChatMessageRow>()) r.message.seq: r,
    };
    expect([bySeq[1]!.first, bySeq[1]!.last], [true, false]);
    expect([bySeq[2]!.first, bySeq[2]!.last], [false, true]);
    expect([bySeq[4]!.first, bySeq[4]!.last], [true, true]);
  });

  test('avatar colour hash matches the other kits', () {
    var n = 0;
    for (final u in 'ann'.codeUnits) {
      n = (n * 31 + u).toSigned(32);
    }
    expect(chatColorIndex('ann', 8), n.abs() % 8);
  });

  ChatClient fakeClient(List<http.Request> calls) {
    final messages = [msgJson(1, 'bob', 'Hi Ann'), msgJson(2, 'ann', 'Hello!')];
    var seq = 2;
    return ChatClient(
      appId: 'a',
      token: () async => jwt('ann'),
      host: 'https://chat.test',
      httpClient: MockClient((req) async {
        calls.add(req);
        final p = req.url.path.replaceFirst('/apps/a/chat/me', '');
        final body = req.body.isEmpty
            ? <String, Object?>{}
            : jsonDecode(req.body) as Map<String, Object?>;
        String json(Object o) => jsonEncode(o);
        if (req.method == 'GET' && p == '/conversations') {
          return http.Response(
            json({
              'conversations': [
                {
                  'id': 'c',
                  'members': [
                    {'user_id': 'ann', 'read_seq': 1},
                    {'user_id': 'bob', 'read_seq': 2},
                  ],
                  'last_seq': seq,
                  'unread': 2,
                  'updated_at': at(2),
                  'last_message': messages.last,
                },
              ],
              'next': '',
            }),
            200,
          );
        }
        if (req.method == 'GET' && p == '/conversations/c') {
          return http.Response(
            json({
              'conversation': {
                'id': 'c',
                'members': [
                  {'user_id': 'ann', 'read_seq': 1},
                  {'user_id': 'bob', 'read_seq': 2},
                ],
                'last_seq': seq,
              },
            }),
            200,
          );
        }
        if (req.method == 'GET' && p == '/conversations/c/messages') {
          return http.Response(
            json({'messages': messages, 'last_seq': seq}),
            200,
          );
        }
        if (req.method == 'GET' && p == '/conversations/c/pins') {
          return http.Response(json({'messages': []}), 200);
        }
        if (req.method == 'POST' && p.endsWith('/pin')) {
          final n = int.parse(p.split('/')[4]);
          final i = messages.indexWhere((m) => m['seq'] == n);
          messages[i] = {
            ...messages[i],
            'pinned_at': at(30),
            'pinned_by': 'ann',
          };
          return http.Response(json({'message': messages[i]}), 200);
        }
        if (req.method == 'POST' && p == '/conversations/c/messages') {
          final m = msgJson(++seq, 'ann', '${body['text'] ?? ''}');
          if (body['reply_to'] case final int r) {
            final q = messages.firstWhere((m) => m['seq'] == r);
            m['reply_to'] = {
              'seq': r,
              'sender': q['sender'],
              'text': q['text'],
            };
          }
          messages.add(m);
          return http.Response(json({'message': m}), 201);
        }
        if (req.method == 'POST' && p == '/conversations/c/read') {
          return http.Response(json({'read_seq': body['seq']}), 200);
        }
        if (req.method == 'POST' && p.endsWith('/reports')) {
          return http.Response(
            json({
              'report': {'id': 'r', 'conversation_id': 'c', 'seq': 1},
            }),
            201,
          );
        }
        return http.Response('{}', 200);
      }),
    );
  }

  testWidgets('ConversationList shows previews and unread counts', (t) async {
    final calls = <http.Request>[];
    final client = fakeClient(calls);
    await client.currentUser();
    String? picked;
    await t.pumpWidget(
      MaterialApp(
        home: HibiraChatTheme(
          displayName: (id) => {'bob': 'Bob Chen'}[id] ?? id,
          child: Scaffold(
            body: ConversationList(
              client: client,
              onSelect: (c) => picked = c.id,
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(calls.first.url.queryParameters['include'], 'last_message');
    expect(find.text('Bob Chen'), findsOneWidget);
    expect(find.text('You: Hello!'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('conversation-c')));
    expect(picked, 'c');
  });

  testWidgets('ConversationView: Seen, send, report, zh-TW strings', (t) async {
    final calls = <http.Request>[];
    final client = fakeClient(calls);
    await client.currentUser();
    await t.pumpWidget(
      MaterialApp(
        home: HibiraChatTheme(
          locale: 'zh-TW',
          child: Scaffold(
            body: ConversationView(client: client, conversationId: 'c'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Hello!'), findsOneWidget);
    expect(find.text('已讀'), findsOneWidget);
    expect(find.text('輸入訊息'), findsOneWidget);
    expect(
      calls.any((c) => c.method == 'POST' && c.url.path.endsWith('/read')),
      isTrue,
    );

    await t.enterText(find.byKey(const ValueKey('chat-input')), 'How are you?');
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    await t.pumpAndSettle();
    final sent = calls.where(
      (c) =>
          c.method == 'POST' &&
          c.url.path.endsWith('/conversations/c/messages'),
    );
    expect(jsonDecode(sent.last.body)['text'], 'How are you?');
    expect(find.text('How are you?'), findsOneWidget);

    await t.longPress(find.byKey(const ValueKey('message-1')));
    await t.pumpAndSettle();
    expect(find.text('檢舉'), findsOneWidget);
    expect(find.text('編輯'), findsNothing);
    await t.tap(find.text('檢舉'));
    await t.pumpAndSettle();
    expect(
      calls.any((c) => c.url.path.endsWith('/messages/1/reports')),
      isTrue,
    );
    expect(find.text('已收到檢舉，謝謝你告訴我們。'), findsOneWidget);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('ConversationView: reply with a quote, pin to the bar', (
    t,
  ) async {
    final calls = <http.Request>[];
    final client = fakeClient(calls);
    await client.currentUser();
    await t.pumpWidget(
      MaterialApp(
        home: HibiraChatTheme(
          displayName: (id) => {'bob': 'Bob Chen'}[id] ?? id,
          child: Scaffold(
            body: ConversationView(client: client, conversationId: 'c'),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-pinned')), findsNothing);

    await t.longPress(find.byKey(const ValueKey('message-1')));
    await t.pumpAndSettle();
    await t.tap(find.text('Reply'));
    await t.pumpAndSettle();
    expect(find.text('Replying to Bob Chen'), findsOneWidget);
    await t.enterText(find.byKey(const ValueKey('chat-input')), 'Sure!');
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    await t.pumpAndSettle();
    final sent = calls.lastWhere(
      (c) =>
          c.method == 'POST' &&
          c.url.path.endsWith('/conversations/c/messages'),
    );
    expect(jsonDecode(sent.body), {'text': 'Sure!', 'reply_to': 1});
    expect(find.byKey(const ValueKey('chat-replying')), findsNothing);
    expect(find.byKey(const ValueKey('quote-1')), findsOneWidget);

    await t.longPress(find.byKey(const ValueKey('message-1')));
    await t.pumpAndSettle();
    await t.tap(find.text('Pin'));
    await t.pumpAndSettle();
    expect(calls.any((c) => c.url.path.endsWith('/messages/1/pin')), isTrue);
    expect(find.byKey(const ValueKey('chat-pinned')), findsOneWidget);
    expect(find.text('Pinned'), findsOneWidget);
  });

  test('mergePins follows loaded messages', () {
    Message pinnedMsg(int seq, String at) =>
        Message.fromJson({...msgJson(seq, 'ann', 'm$seq'), 'pinned_at': at});
    final a = pinnedMsg(1, 't1');
    final old = pinnedMsg(9, 't0');
    final b = pinnedMsg(2, 't2');
    final aUnpinned = msg(1, 'ann', 'm1');
    expect(mergePins([a, old], [aUnpinned, b]).map((m) => m.seq), [2, 9]);
  });
}
