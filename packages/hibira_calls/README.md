# hibira_calls

Voice and video calls of up to 8 people in [Hibira Chat API](https://hibira.io/chat-api)
conversations, for Flutter, on top of [`hibira_chat`](https://pub.dev/packages/hibira_chat)
and [`flutter_webrtc`](https://pub.dev/packages/flutter_webrtc). Hibira keeps
track of who is in the call and runs the media servers, so you need no media
server of your own.

- **`CallSession.start`** rings the other members of a conversation and joins.
- **`CallSession.join`** answers a call; `chat.incomingCalls()` tells you
  which call is ringing.
- A `ChangeNotifier` with the participants, their mute state, the user's own
  `localStream` and the others' `remoteStreams` by user ID.
- `setMuted`, `setCamera`, `switchCamera` and `leave`. The call ends when
  fewer than two are left, and a system message with its length is added to
  the conversation.

## Install

```sh
flutter pub add hibira_calls
```

Calls are on for every app that uses the Chat API; change them on the app's
Chat API tab in the Hibira console, or with
`PUT https://hibira.io/api/v1/apps/{app_id}/chat/calls/settings` and an API token. Then follow
flutter_webrtc's setup: microphone and camera permissions in
`Info.plist` (`NSMicrophoneUsageDescription`, `NSCameraUsageDescription`)
and `AndroidManifest.xml` (`RECORD_AUDIO`, `CAMERA`).

## Usage

```dart
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:hibira_calls/hibira_calls.dart';
import 'package:hibira_chat/hibira_chat.dart';

// Ring the other members and join (video publishes the front camera):
final call = await CallSession.start(chat, 'trip-1', video: true);

// Someone else's call:
final incoming = chat.incomingCalls();
incoming.changes.listen((c) {
  // c != null: show answer / decline
});
// Answer:  await CallSession.join(chat, c.conversationId, c.id);
// Decline: await incoming.decline();

// In the call: render each participant's video
final renderer = RTCVideoRenderer()..initialize();
renderer.srcObject = call.remoteStreams[userId];   // audio plays by itself
// RTCVideoView(renderer)

await call.setMuted(true);
await call.setCamera(false);
await call.leave();
```

`ChatClient` in `hibira_chat` also has the call routes on their own
(`startCall`, `activeCall`, `joinCall`, `declineCall`, `leaveCall`,
`callTracks`, `renegotiate`, `callState`, `callHeartbeat`) and `chat.call`
events in `callEvents`. Members get a push notification when a call rings
while the app is closed. Each plan includes a number of call minutes a month,
counted per participant.

## 中文摘要

`hibira_calls` 讓 Hibira Chat API 的對話直接通話（語音或視訊，最多 8 人），以 `hibira_chat` 和 `flutter_webrtc` 為基礎。`CallSession.start` 發起並加入、`CallSession.join` 接聽、`chat.incomingCalls()` 告訴你有誰打來；`remoteStreams` 是其他人的畫面，聲音會自動播放。媒體伺服器由 Hibira 負責，通話預設開啟，可在 Hibira 主控台該 App 的 Chat API 分頁調整，或用 API 權杖呼叫 `PUT /api/v1/apps/{app_id}/chat/calls/settings`。每個方案每月含一定的通話分鐘數（以每位參與者計）。
