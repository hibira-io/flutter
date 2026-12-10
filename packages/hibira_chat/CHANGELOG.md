## 0.2.1

- Quoted replies (`send(replyTo:)`, `Message.replyTo` as a `Quote` that
  follows edits and deletes of the original), mentions (`mentions:`, pushed
  even to offline members), pins (`pin` / `unpin` / `pins`,
  `ChatConversation.pin(seq, on:)`), forwarding (`forward`,
  `Message.forwarded`) and link previews (`Message.links`,
  `linkPreview: false` to skip).

## 0.2.0

- `conversations(previews: true)` and `conversationList(previews: true)`
  return and keep live each conversation's `lastMessage` (the server's
  `include=last_message`), for list preview lines. Used by
  [`hibira_chat_ui`](https://pub.dev/packages/hibira_chat_ui).
- Calls: the call routes on `ChatClient` (`startCall`, `activeCall`,
  `joinCall`, `declineCall`, `leaveCall`, `callTracks`, `closeCallTracks`,
  `renegotiate`, `callState`, `callHeartbeat`), `chat.call` events in
  `callEvents`, and `incomingCalls()` for the ringing screen. Used by
  [`hibira_calls`](https://pub.dev/packages/hibira_calls).

## 0.1.0

- First release: `ChatClient` for the Chat API's user routes, live `chat.*`
  events from a signed-in `HibiraClient`, and `ChatConversation` /
  `ChatConversationList` that keep a conversation and the user's
  conversations (with unread counts) up to date.
