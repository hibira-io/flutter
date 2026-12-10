## 0.1.0

- First release: `ConversationList` (previews, times, unread badges, pull to
  refresh, paging) and `ConversationView` (grouped bubbles, day separators,
  history paging, Seen, typing, reactions, images and files, edit / delete /
  translate / report from a long press), plus `ChatComposer`,
  `ChatTypingIndicator`, `ChatAvatar` and `HibiraChatTheme` (light / dark
  colours, strings in English, 繁體中文, 简体中文, 日本語, 한국어, ไทย and Tiếng Việt).
- Quoted replies (quote in the bubble, "Replying to" bar in the composer),
  link preview cards (`onOpenLink`), forwarded label, a pinned bar,
  Reply / Forward (`onForward`) / Pin / Unpin in the long-press sheet
  (`pins: false` hides them), `MessageSearch` and `mergePins`. Needs
  `hibira_chat` 0.2.1.
