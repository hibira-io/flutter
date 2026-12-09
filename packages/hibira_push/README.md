# hibira_push

Push notifications for Flutter apps with [Hibira Push](https://hibira.io), the
Beams-compatible push service of Hibira. This plugin wraps the native
[hibira-push-android](https://github.com/hibira-io/hibira-push-android) (FCM)
and [hibira-push-ios](https://github.com/hibira-io/hibira-push-ios) (APNs)
SDKs.

- Android 7 (API 24) and later, iOS 15 and later.
- Device interests, authenticated users, foreground messages and taps.
- Works next to other Firebase plugins.

For realtime channels, see [`hibira`](https://pub.dev/packages/hibira).

## Install

```sh
flutter pub add hibira_push
```

### Android

Delivery uses Firebase Cloud Messaging, so the app needs a Firebase project.

1. Add the app in the Firebase console and put `google-services.json` in
   `android/app`.
2. Apply the Google services plugin. In `android/settings.gradle.kts`:

   ```kotlin
   plugins {
       // ...
       id("com.google.gms.google-services") version "4.4.2" apply false
   }
   ```

   and in `android/app/build.gradle.kts`:

   ```kotlin
   plugins {
       // ...
       id("com.google.gms.google-services")
   }
   ```

3. Upload the FCM service account JSON in the Hibira portal (app page, Push
   notifications).

The plugin pulls `hibira-push-android` from JitPack by itself.

### iOS

The iOS SDK is a Swift package, so the app needs Flutter's Swift Package
Manager support (on by default in recent Flutter; otherwise run
`flutter config --enable-swift-package-manager`).

1. In Xcode, add the **Push Notifications** capability to the Runner target,
   and **Background Modes > Remote notifications** if you send silent pushes.
2. Upload your APNs `.p8` key in the Hibira portal (app page, Push
   notifications).
3. In `ios/Runner/AppDelegate.swift`, let the plugin see notifications while
   the app is open and when the user taps one:

   ```swift
   import UserNotifications

   // in application(_:didFinishLaunchingWithOptions:), before super:
   UNUserNotificationCenter.current().delegate = self
   ```

## Use

```dart
import 'package:hibira_push/hibira_push.dart';

final push = HibiraPush.instance;

await push.start('YOUR_INSTANCE_ID');
await push.requestPermission();
await push.addDeviceInterest('hello');
```

Call `start` at every app start. The instance ID is on the app's Push
notifications card in the portal. `requestPermission` shows the system prompt
(Android 13 and later, and iOS) and registers with APNs on iOS.

```dart
push.onMessage.listen((m) {
  // Arrived while the app is open. The system shows nothing; you decide.
  print('${m.title}: ${m.body} ${m.data}');
});

push.onMessageOpenedApp.listen((m) => openScreen(m.data));
final launchedBy = await push.getInitialMessage();
```

### Interests

```dart
await push.setDeviceInterests({'news', 'team-7'});
await push.removeDeviceInterest('news');
final interests = await push.getDeviceInterests();
push.onInterestsChanged.listen(print);
```

### Authenticated users

Link the device to a user so your server can publish to the user on all their
devices:

```dart
await push.setUserId(
  'user-1',
  HibiraPushTokenProvider(
    Uri.parse('https://api.example.com/push-auth'),
    headers: () async => {'Authorization': 'Bearer ${await session.token()}'},
  ),
);
```

The provider GETs `https://api.example.com/push-auth?user_id=user-1`, and
your backend returns `{"token": "..."}` made with `generateToken` from any
Beams-compatible server SDK and your Hibira secret key. Use
`HibiraPushTokenProvider.custom((userId) async => ...)` to fetch the token
some other way. Call `setUserId` at every start while the user is signed in,
and `clearAllState()` on sign-out.

### Tags and segments

Tags put devices into segments made in the portal (Push → Segments):

```dart
await push.setTags({'plan': 'pro', 'city': 'taipei', 'trial': null}); // null deletes
```

A journey in the portal set to "When an event happens" starts when the app
reports that event:

```dart
await push.track('purchase'); // 1 to 64 letters, digits, _ . : -
```

The SDKs also record sessions (last active, language, app version), so
segments such as "inactive for 7 days" work without extra code.

### In-app messages

In-app messages are the pop-ups and banners you make in the portal (Push →
In-app messages) or through the API. The native SDKs show them over your
Flutter UI as a modal, full screen, or a banner at the top or bottom.

```dart
await push.start('YOUR_INSTANCE_ID');
await push.inApp.start();          // shows "When the app opens" messages
push.inApp.trigger('checkout');    // shows "When an event happens" messages
push.inApp.onAction.listen((a) => print('${a.messageId} ${a.buttonId}'));
```

- Each trigger shows one message: the highest priority one whose schedule and
  frequency allow it. The SDK remembers what this device has seen;
  `resetFrequency()` forgets it.
- A new session starts each time the app comes back after 30 minutes or more
  away.
- Buttons open `https://` links and deep links, set a tag, or close the
  message. Pass `handleLinks: true` to `inApp.start()` to open links yourself
  from `onAction` (for example with go_router).
- Impressions, clicks and dismissals show on the message's report in the
  portal. `locale` picks the translation; the default is the device's
  language.

中文摘要：`setTags()` 為裝置設定標籤，用於入口網站的分眾；`track('purchase')` 回報事件，讓裝置進入設成「發生某個事件時」的旅程；SDK 也會自動回報工作階段（最後活躍時間、語言、App 版本）。`push.inApp` 顯示入口網站或 API 建立的 App 內訊息，由原生 SDK 疊在 Flutter 畫面上（對話框、全螢幕、上方或下方橫幅）。`inApp.start()` 顯示「開啟 App 時」的訊息，`inApp.trigger('事件')` 顯示「發生事件時」的訊息；每次只顯示一則優先順序最高且符合排程與頻率的訊息。按鈕可開連結、深層連結、設定標籤或關閉，`handleLinks: true` 時改由你在 `onAction` 自行處理連結。

### Host

The SDKs use `https://api.hibira.io`. For a self-hosted server or another
region, pass `start('...', endpoint: 'https://push.example.com')`.

## Moving from pusher_beams

| pusher_beams | hibira_push |
|---|---|
| `PusherBeams.instance.start(id)` | `HibiraPush.instance.start(id)` |
| `addDeviceInterest` / `setDeviceInterests` / `getDeviceInterests` | same names |
| `setUserId(id, BeamsAuthProvider()..authUrl = ..., onSuccess, onError)` | `await setUserId(id, HibiraPushTokenProvider(Uri.parse(...)))` |
| `onMessageReceivedInTheForeground(cb)` | `onMessage.listen(cb)` |
| `onInterestChanges(cb)` | `onInterestsChanged.listen(cb)` |

Devices register again on first start with the new SDK.

## License

MIT. See [LICENSE](LICENSE).
