import 'package:flutter_test/flutter_test.dart';
import 'package:hibira_live_chat/hibira_live_chat.dart';

void main() {
  test('url carries the visitor after #', () {
    const o = LiveChatOptions(
      workspace: 'ws_sakura',
      appId: 'Com.SakuraTea.Shop',
      user: LiveChatUser(
        id: 'u 42',
        hash: 'abc',
        name: 'Kei Tanaka',
        email: 'kei@example.com',
      ),
      screen: 'orders/42',
      topic: 'sales',
      language: 'ja',
      color: '#e5484d',
    );
    expect(
      o.url().toString(),
      'https://api.hibira.io/live-chat/w/app/ws_sakura?app=com.sakuratea.shop&lang=ja#user_id=u%2042&user_hash=abc&name=Kei%20Tanaka&email=kei%40example.com&screen=orders%2F42&topic=sales&color=%23e5484d',
    );
  });

  test('guest url', () {
    const o = LiveChatOptions(
      workspace: 'ws_sakura',
      appId: 'com.sakuratea.shop',
      name: 'Kei',
      baseUrl: 'https://chat.example.com/',
    );
    expect(
      o.url(deviceLanguage: 'en-US').toString(),
      'https://chat.example.com/w/app/ws_sakura?app=com.sakuratea.shop&lang=en-US#name=Kei',
    );
  });

  test('events', () {
    expect(LiveChatEvent.parse('{"type":"ready"}'), isA<LiveChatReady>());
    expect(LiveChatEvent.parse('{"type":"close"}'), isA<LiveChatClose>());
    final m = LiveChatEvent.parse(
      '{"type":"message","name":"Aya","text":"Hi"}',
    );
    expect(m, isA<LiveChatMessage>());
    expect((m as LiveChatMessage).text, 'Hi');
    expect(LiveChatEvent.parse('{"type":"other"}'), isNull);
    expect(LiveChatEvent.parse('nope'), isNull);
  });

  test('links', () {
    const o = LiveChatOptions(workspace: 'ws_sakura', appId: 'x.y');
    expect(
      o.staysInChat(
        Uri.parse('https://api.hibira.io/live-chat/w/app/ws_sakura?app=x'),
      ),
      isTrue,
    );
    expect(
      o.staysInChat(Uri.parse('https://api.hibira.io/live-chat/w/f/a/b.pdf')),
      isFalse,
    );
    expect(o.staysInChat(Uri.parse('https://sakuratea.example/')), isFalse);
  });
}
