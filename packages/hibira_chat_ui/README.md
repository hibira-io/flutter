# hibira_chat_ui

Ready-made Flutter chat screens for the [Hibira Chat API](https://hibira.io/chat-api),
on top of [`hibira_chat`](https://pub.dev/packages/hibira_chat). A working
chat in a few lines, themable, in 7 languages, with no plugins (Android,
iOS, web, desktop).

- **`ConversationList`**: the user's conversations, latest first, with
  avatar, title, last-message preview, time and unread badge; live, with
  pull to refresh and paging.
- **`ConversationView`**: one conversation: bubbles grouped by sender, day
  separators, older messages as the user scrolls up, "Seen" under your last
  read message, typing indicator, reaction chips, images and files,
  edited/deleted states, quoted replies, link preview cards, forwarded
  labels, a pinned bar at the top, and a long-press sheet to react, reply,
  copy, forward, pin, edit, delete, translate or report.
- **`MessageSearch`**: searches one conversation; `onSelect` gets the hit.
- **`ChatComposer`**, **`ChatTypingIndicator`**, **`ChatAvatar`** and the
  formatting helpers (`chatPreview`, `chatRows`, ...) for custom layouts.
- **`HibiraChatTheme`**: `ChatColors.light` / `ChatColors.dark` (follows the
  platform by default) or your own, built-in strings in English, 繁體中文,
  简体中文, 日本語, 한국어, ไทย and Tiếng Việt, all replaceable.

## Use it with an AI coding assistant

Add the [Hibira MCP server](https://hibira.io/mcp-server) to Claude Code,
Cursor or Codex and ask: *"Add a chat screen with hibira_chat_ui, with a
user-token endpoint on my server."* It creates the app, turns on the Chat
API and follows the integration guide.

## Install

```sh
flutter pub add hibira_chat_ui
```

Your backend gives the app a user token and a user authentication endpoint,
as in [`hibira_chat`](https://pub.dev/packages/hibira_chat#your-server).

## Use

```dart
import 'package:hibira/hibira.dart';
import 'package:hibira_chat_ui/hibira_chat_ui.dart';

final realtime = HibiraClient(
  'YOUR_APP_KEY',
  options: HibiraOptions(userAuthEndpoint: Uri.parse('https://api.example.com/pusher/user-auth')),
);
await realtime.connect();
realtime.signIn();
final chat = ChatClient(appId: 'YOUR_APP_ID', token: api.fetchChatToken, realtime: realtime);

// A list...
HibiraChatTheme(
  displayName: (id) => users[id]?.name ?? id,
  avatarUrl: (id) => users[id]?.photo,
  child: ConversationList(
    client: chat,
    onSelect: (c) => Navigator.push(context, MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(c.name ?? '')),
        body: ConversationView(client: chat, conversationId: c.id, language: 'zh-TW'),
      ),
    )),
  ),
);
```

Attachments: pass `onPickAttachment` and return the file from
`file_picker` or `image_picker`:

```dart
ConversationView(
  client: chat,
  conversationId: id,
  onPickAttachment: () async {
    final r = await FilePicker.platform.pickFiles(withData: true);
    final f = r?.files.single;
    return f == null ? null : ChatUpload(name: f.name, contentType: lookupMimeType(f.name) ?? 'application/octet-stream', bytes: f.bytes!);
  },
  onOpenAttachment: (a) => launchUrl(Uri.parse(a.url!)),
);
```

Restyle with `colors: ChatColors.light.copyWith(accent: const Color(0xFFE5484D), radius: 12)`,
reword with `strings: ChatStrings.english.copyWith(placeholder: 'Ask us anything')`.
The list asks the server for each conversation's last message
(`include=last_message`); `previews: false` skips it. Pass
`onOpenLink: (url) => launchUrl(Uri.parse(url))` to open link previews,
and `onForward: (m) => pickTarget(m)` to offer Forward (then call
`chat.forward(target, id, m.seq)`); `pins: false` hides Pin and the pinned
bar.

## 中文摘要

`hibira_chat_ui` 是 Hibira Chat API 的現成 Flutter 聊天畫面：`ConversationList`（對話列表，含最後一則訊息預覽、時間、未讀數、下拉重新整理）與 `ConversationView`（訊息泡泡、日期分隔、往上捲載入更早訊息、已讀、輸入中、表情回應、圖片與檔案、引用回覆、連結預覽卡、轉傳標示、頂部釘選列，長按選單可回應／回覆／複製／轉傳／釘選／編輯／刪除／翻譯／檢舉），另有 `MessageSearch` 搜尋單一對話。`HibiraChatTheme` 可設定淺色／深色、7 種語言字串、使用者名稱與頭像。不含任何 plugin，Android、iOS、Web、桌面都能用。
