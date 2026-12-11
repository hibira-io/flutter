import 'package:hibira_chat/hibira_chat.dart';

import 'strings.dart';

String _pad(int n) => n.toString().padLeft(2, '0');

/// A time as the API sends it (RFC 3339, any fraction digits), in local
/// time, or null.
DateTime? parseChatTime(String? s) {
  if (s == null || s.isEmpty) return null;
  return DateTime.tryParse(s)?.toLocal();
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "14:05".
String chatClock(String? s) {
  final d = parseChatTime(s);
  return d == null ? '' : '${_pad(d.hour)}:${_pad(d.minute)}';
}

/// "14:05" today, "Yesterday", or a short date: a conversation list's time
/// column.
String chatListTime(String? s, ChatStrings strings, {DateTime? now}) {
  final d = parseChatTime(s);
  if (d == null) return '';
  final n = (now ?? DateTime.now()).toLocal();
  if (_sameDay(d, n)) return chatClock(s);
  if (_sameDay(d, DateTime(n.year, n.month, n.day - 1))) {
    return strings.yesterday;
  }
  final md = '${d.month}/${d.day}';
  return d.year == n.year ? md : '${d.year}/$md';
}

/// "Today", "Yesterday" or a date: a day separator between messages.
String chatDay(String? s, ChatStrings strings, {DateTime? now}) {
  final d = parseChatTime(s);
  if (d == null) return '';
  final n = (now ?? DateTime.now()).toLocal();
  if (_sameDay(d, n)) return strings.today;
  if (_sameDay(d, DateTime(n.year, n.month, n.day - 1))) {
    return strings.yesterday;
  }
  return '${d.year}/${d.month}/${d.day}';
}

/// Up to two initials of a name.
String chatInitials(String? name) {
  final words = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  String first(String w, int n) => String.fromCharCodes(w.runes.take(n));
  if (words.length == 1) return first(words[0], 2).toUpperCase();
  return (first(words.first, 1) + first(words.last, 1)).toUpperCase();
}

/// A colour index for a user, the same on every Hibira Chat UI kit.
int chatColorIndex(String key, int count) {
  var n = 0;
  for (final u in key.codeUnits) {
    n = (n * 31 + u).toSigned(32);
  }
  return n.abs() % count;
}

/// The one-line preview of a message in a conversation list.
String chatPreview(
  Message? m,
  ChatStrings strings, {
  required String me,
  String Function(String)? displayName,
  String? language,
}) {
  if (m == null) return '';
  if (m.isDeleted) return strings.deleted;
  var text = m.textFor(language).replaceAll(RegExp(r'\s+'), ' ').trim();
  if (text.isEmpty && m.attachments.isNotEmpty) {
    final name = m.attachments.first.name;
    text = '📎 ${name.isEmpty ? strings.attachment : name}';
  }
  final sender = m.sender;
  if (m.isSystem || sender == null) return text;
  final who = sender == me
      ? strings.you
      : (m.name ?? displayName?.call(sender) ?? sender);
  return '$who: $text';
}

/// A conversation's name, or the other members' names.
String chatTitle(
  Conversation c, {
  required String me,
  String Function(String)? displayName,
}) {
  final name = c.name;
  if (name != null) return name;
  final others = [
    for (final m in c.members)
      if (m.userId != me) displayName?.call(m.userId) ?? m.userId,
  ].join(', ');
  return others.isEmpty ? c.id : others;
}

/// One row of a conversation's message list.
sealed class ChatRow {
  const ChatRow(this.key);
  final String key;
}

/// A day separator.
class ChatDayRow extends ChatRow {
  const ChatDayRow(super.key, this.label);
  final String label;
}

/// A system message.
class ChatSystemRow extends ChatRow {
  const ChatSystemRow(super.key, this.message);
  final Message message;
}

/// A message; [first] / [last]: it starts / ends a run by the same sender.
class ChatMessageRow extends ChatRow {
  const ChatMessageRow(super.key, this.message, this.first, this.last);
  final Message message;
  final bool first;
  final bool last;
}

/// The rows of a list drawn newest first (a reversed ListView): day
/// separators, and each message marked as the first or last of a run by the
/// same sender within [gap].
List<ChatRow> chatRows(
  List<Message> messages,
  ChatStrings strings, {
  Duration gap = const Duration(minutes: 5),
  DateTime? now,
}) {
  bool sameDay(Message a, Message b) {
    final da = parseChatTime(a.createdAt), db = parseChatTime(b.createdAt);
    return da != null && db != null && _sameDay(da, db);
  }

  bool joins(Message? a, Message? b) {
    if (a == null || b == null) return false;
    if (a.sender == null || a.sender != b.sender || a.isSystem || b.isSystem) {
      return false;
    }
    final da = parseChatTime(a.createdAt), db = parseChatTime(b.createdAt);
    if (da == null || db == null) return false;
    return db.difference(da).abs() < gap && _sameDay(da, db);
  }

  final rows = <ChatRow>[];
  for (var i = 0; i < messages.length; i++) {
    final m = messages[i];
    final prev = i > 0 ? messages[i - 1] : null;
    final next = i + 1 < messages.length ? messages[i + 1] : null;
    if (parseChatTime(m.createdAt) != null &&
        (prev == null || !sameDay(prev, m))) {
      rows.add(
        ChatDayRow('day-${m.seq}', chatDay(m.createdAt, strings, now: now)),
      );
    }
    rows.add(
      m.isSystem
          ? ChatSystemRow('m-${m.seq}', m)
          : ChatMessageRow('m-${m.seq}', m, !joins(prev, m), !joins(m, next)),
    );
  }
  return rows.reversed.toList();
}

/// The pinned bar's list after [loaded] changed: pins and unpins seen in
/// loaded messages win; pins of messages not loaded stay. Newest pin first.
List<Message> mergePins(List<Message> pinned, List<Message> loaded) {
  final bySeq = {for (final m in loaded) m.seq: m};
  final out = <Message>[];
  for (final p in pinned) {
    final m = bySeq[p.seq];
    if (m == null) {
      out.add(p);
    } else if (m.isPinned && !m.isDeleted) {
      out.add(m);
    }
  }
  for (final m in loaded) {
    if (m.isPinned && !m.isDeleted && !out.any((o) => o.seq == m.seq)) {
      out.add(m);
    }
  }
  out.sort((a, b) => (b.pinnedAt ?? '').compareTo(a.pinnedAt ?? ''));
  return out;
}
