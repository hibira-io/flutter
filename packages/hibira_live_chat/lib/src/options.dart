import 'dart:convert';

/// The chat to show and what the app knows about the visitor.
class LiveChatOptions {
  const LiveChatOptions({
    required this.workspace,
    this.appId,
    this.user,
    this.name,
    this.email,
    this.screen,
    this.topic,
    this.language,
    this.color,
    this.baseUrl = defaultBaseUrl,
  });

  /// Live Chat's address.
  static const defaultBaseUrl = 'https://api.hibira.io/live-chat';

  /// The workspace ID (Live Chat › Widget).
  final String workspace;

  /// The iOS bundle ID or Android package name listed in Live Chat ›
  /// Mobile apps. Required: Flutter cannot read it without a plugin.
  final String? appId;

  /// Your signed-in user, verified with a hash your server makes; null for a
  /// guest.
  final LiveChatUser? user;

  /// A guest's name, when the app knows it (not verified).
  final String? name;

  /// A guest's email, when the app knows it (not verified).
  final String? email;

  /// The screen that opened the chat ("orders/42"); the team sees
  /// `app://<app ID>/<screen>`.
  final String? screen;

  /// "sales" marks a new conversation as a sales inquiry.
  final String? topic;

  /// The chat's language (BCP 47: "ja", "zh-TW"); the device's by default.
  final String? language;

  /// A colour that wins over the workspace's ("#e5484d").
  final String? color;

  /// Live Chat's address; change it only for a self-hosted Hibira.
  final String baseUrl;

  /// The page the web view loads: `/w/app/<workspace>?app=<id>`, with the
  /// visitor's details after "#", which never reach a server log.
  Uri url({String? deviceLanguage}) {
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final lang = language ?? deviceLanguage ?? '';
    final q = StringBuffer('app=${_esc((appId ?? '').toLowerCase())}');
    if (lang.isNotEmpty) q.write('&lang=${_esc(lang)}');
    final f = <String, String>{};
    final u = user;
    if (u != null) {
      f['user_id'] = u.id;
      f['user_hash'] = u.hash;
    }
    final n = u?.name ?? name;
    final e = u?.email ?? email;
    if (n != null) f['name'] = n;
    if (e != null) f['email'] = e;
    if (screen != null) f['screen'] = screen!;
    if (topic != null) f['topic'] = topic!;
    if (color != null) f['color'] = color!;
    final frag = f.entries
        .map((x) => '${_esc(x.key)}=${_esc(x.value)}')
        .join('&');
    return Uri.parse(
      '$base/w/app/${_esc(workspace)}?$q${frag.isEmpty ? '' : '#$frag'}',
    );
  }

  /// Whether a link stays in the web view (Live Chat's own page) or goes to
  /// the system (links in messages, files, the privacy policy).
  bool staysInChat(Uri link) {
    if (link.scheme == 'about' ||
        link.scheme == 'blob' ||
        link.scheme == 'data') {
      return true;
    }
    final b = Uri.parse(baseUrl);
    final path = b.path.endsWith('/')
        ? b.path.substring(0, b.path.length - 1)
        : b.path;
    return link.scheme == b.scheme &&
        link.host == b.host &&
        link.port == b.port &&
        link.path.startsWith('$path/w/app/');
  }

  static String _esc(String s) => Uri.encodeComponent(s);
}

/// A signed-in user of your app. [hash] is HMAC-SHA256 of [id] with the
/// workspace's identity secret (Live Chat › Widget › Verified visitors),
/// made on your server, never in the app.
class LiveChatUser {
  const LiveChatUser({
    required this.id,
    required this.hash,
    this.name,
    this.email,
  });

  final String id;
  final String hash;
  final String? name;
  final String? email;
}

/// What the chat tells the app.
sealed class LiveChatEvent {
  const LiveChatEvent();

  /// The event in a message from the page's bridge, null for anything else.
  static LiveChatEvent? parse(String json) {
    Object? o;
    try {
      o = jsonDecode(json);
    } on FormatException {
      return null;
    }
    if (o is! Map) return null;
    String str(String k) => o is Map && o[k] is String ? o[k] as String : '';
    return switch (str('type')) {
      'ready' => const LiveChatReady(),
      'close' => const LiveChatClose(),
      'message' => LiveChatMessage(name: str('name'), text: str('text')),
      _ => null,
    };
  }
}

/// The chat has loaded.
class LiveChatReady extends LiveChatEvent {
  const LiveChatReady();
}

/// The visitor closed the chat.
class LiveChatClose extends LiveChatEvent {
  const LiveChatClose();
}

/// The team (or the AI assistant) wrote: [text] is the first 140
/// characters.
class LiveChatMessage extends LiveChatEvent {
  const LiveChatMessage({required this.name, required this.text});

  final String name;
  final String text;
}
