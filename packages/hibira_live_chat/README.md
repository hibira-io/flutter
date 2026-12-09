# hibira_live_chat

Your [Hibira Live Chat](https://hibira.io/live-chat) support chat, full screen
inside your Flutter app: the same AI assistant, team inbox, business hours,
help articles, photos and files, and look as the website widget. Conversations
carry on between launches.

## Set up

1. In Live Chat › Mobile apps, add the app's iOS bundle ID and Android package
   name (`com.example.shop`). Each app ID counts as one site of your plan.
2. Add the package:

```sh
flutter pub add hibira_live_chat
```

## Open the chat

```dart
import 'package:hibira_live_chat/hibira_live_chat.dart';

HibiraLiveChat.open(
  context,
  const LiveChatOptions(
    workspace: 'ws_...',
    appId: 'com.example.shop', // as listed in Mobile apps
    screen: 'orders',
  ),
  onEvent: (e) {
    if (e is LiveChatMessage) debugPrint('${e.name}: ${e.text}');
  },
);
```

Or put `LiveChatView(options: ...)` in your own route or tab.

| Option | |
| --- | --- |
| `workspace` | The workspace ID (Live Chat › Widget). |
| `appId` | The bundle ID / package name listed in Mobile apps. |
| `user` | `LiveChatUser(id:, hash:, name:, email:)` for a signed-in user. `hash` is HMAC-SHA256 of the ID with the workspace's identity secret, made on your server (Live Chat › Widget › Verified visitors). |
| `name`, `email` | A guest's details, when the app knows them. |
| `screen` | The screen that opened the chat; the team sees `app://<app ID>/<screen>`. |
| `topic` | `'sales'` marks a new conversation as a sales inquiry. |
| `language`, `color` | Override the device language and the workspace colour. |

The route pops when the visitor closes the chat. Photos and files use the
system picker; links in messages open in the browser.

Full guide: [hibira.io/guides/live-chat-mobile](https://hibira.io/guides/live-chat-mobile).

## 中文摘要

`hibira_live_chat` 在 Flutter App 內以全螢幕顯示 Hibira Live Chat，AI 助理、客服收件匣、營業時間和外觀都跟網站小工具一樣，對話會延續到下次開啟。先在 Live Chat › Mobile apps 加入 iOS bundle ID 和 Android package name（每個算方案裡的一個網站），再呼叫 `HibiraLiveChat.open(context, LiveChatOptions(workspace: 'ws_...', appId: '...'))`。已登入使用者可帶 `LiveChatUser`，hash 由你的伺服器產生。
