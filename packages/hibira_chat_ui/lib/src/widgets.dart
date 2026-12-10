import 'dart:async';

// Material still ships with every Flutter SDK this package supports (3.32+);
// package:material_ui is only its new home from 3.47 on.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hibira_chat/hibira_chat.dart';

import 'format.dart';
import 'theme.dart';

/// The reactions offered on a long press, in order.
const defaultChatReactions = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

const _avatarColors = [
  Color(0xFFE5484D),
  Color(0xFFF76B15),
  Color(0xFFFFB224),
  Color(0xFF30A46C),
  Color(0xFF12A594),
  Color(0xFF0090FF),
  Color(0xFF6E56CF),
  Color(0xFFD6409F),
];

/// A file the user picked, for [ConversationView.onPickAttachment].
class ChatUpload {
  const ChatUpload({
    required this.name,
    required this.contentType,
    required this.bytes,
  });
  final String name;
  final String contentType;
  final Uint8List bytes;
}

/// A user's picture, or their initials on a colour picked from their ID.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({super.key, this.userId, this.name, this.size = 36});

  final String? userId;
  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ui = HibiraChatTheme.of(context);
    final id = userId;
    final url = id == null ? null : ui.avatarUrl(id);
    final label = name ?? (id == null ? '' : ui.displayName(id));
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _avatarColors[chatColorIndex(id ?? label, _avatarColors.length)],
      ),
      child: Text(
        chatInitials(label),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: size * 0.4,
        ),
      ),
    );
    return ExcludeSemantics(
      child: url == null
          ? fallback
          : ClipOval(
              child: Image.network(
                url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}

/// The user's conversations, latest first, with avatar, title, last-message
/// preview, time and unread badge. Live, with pull to refresh and paging.
class ConversationList extends StatefulWidget {
  const ConversationList({
    super.key,
    required this.client,
    required this.onSelect,
    this.previews = true,
    this.pageSize = 30,
    this.title,
  });

  final ChatClient client;
  final void Function(Conversation conversation) onSelect;

  /// Ask the server for each conversation's last message.
  final bool previews;
  final int pageSize;

  /// The row title (default: the name, or the other members' names).
  final String Function(Conversation conversation)? title;

  @override
  State<ConversationList> createState() => _ConversationListState();
}

class _ConversationListState extends State<ConversationList> {
  late ChatConversationList _list;
  StreamSubscription<ChatConversationListState>? _sub;

  @override
  void initState() {
    super.initState();
    _open();
  }

  void _open() {
    _list = widget.client.conversationList(
      pageSize: widget.pageSize,
      previews: widget.previews,
    );
    _sub = _list.changes.listen((_) => setState(() {}));
    _list.start();
  }

  @override
  void didUpdateWidget(ConversationList old) {
    super.didUpdateWidget(old);
    if (old.client != widget.client || old.previews != widget.previews) {
      _sub?.cancel();
      _list.dispose();
      _open();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = HibiraChatTheme.of(context);
    final c = ui.colors;
    final s = _list.state;
    if (s.loading && s.conversations.isEmpty) {
      return ColoredBox(
        color: c.background,
        child: Center(child: CircularProgressIndicator(color: c.accent)),
      );
    }
    if (s.conversations.isEmpty) {
      return ColoredBox(
        color: c.background,
        child: Center(
          child: Text(
            ui.strings.noConversations,
            style: TextStyle(color: c.mutedText),
          ),
        ),
      );
    }
    return ColoredBox(
      color: c.background,
      child: RefreshIndicator(
        color: c.accent,
        onRefresh: _list.refresh,
        child: ListView.separated(
          itemCount: s.conversations.length + (s.loadingMore ? 1 : 0),
          separatorBuilder: (_, _) => Divider(height: 0.5, color: c.border),
          itemBuilder: (context, i) {
            if (i >= s.conversations.length) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: CircularProgressIndicator(color: c.accent),
                ),
              );
            }
            if (i >= s.conversations.length - 3 && s.hasMore) {
              _list.loadMore();
            }
            return _row(ui, s.conversations[i]);
          },
        ),
      ),
    );
  }

  Widget _row(ChatUi ui, Conversation conv) {
    final c = ui.colors;
    final me = widget.client.userId;
    final name =
        widget.title?.call(conv) ??
        chatTitle(conv, me: me, displayName: ui.displayName);
    final unread = conv.unread ?? 0;
    final others = [
      for (final m in conv.members)
        if (m.userId != me) m.userId,
    ];
    return Semantics(
      button: true,
      label: unread > 0 ? '$name, $unread' : name,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('conversation-${conv.id}'),
        onTap: () => widget.onSelect(conv),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              others.length == 1
                  ? ChatAvatar(userId: others.first, size: 48)
                  : ChatAvatar(userId: conv.id, name: name, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.text,
                              fontSize: 16,
                              fontWeight: unread > 0
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          chatListTime(
                            conv.lastMessage?.createdAt ?? conv.updatedAt,
                            ui.strings,
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: unread > 0 ? c.accent : c.mutedText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chatPreview(
                              conv.lastMessage,
                              ui.strings,
                              me: me,
                              displayName: ui.displayName,
                              language: ui.locale,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              color: unread > 0 ? c.text : c.mutedText,
                            ),
                          ),
                        ),
                        if (unread > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.accent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              unread > 99 ? '99+' : '$unread',
                              style: TextStyle(
                                color: c.onAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Ann is typing…" for the members typing now.
class ChatTypingIndicator extends StatelessWidget {
  const ChatTypingIndicator({super.key, required this.users});
  final Iterable<String> users;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const SizedBox.shrink();
    final ui = HibiraChatTheme.of(context);
    final s = ui.strings;
    final text = users.length == 1
        ? s.format(s.typingOne, {'name': ui.displayName(users.first)})
        : s.format(s.typingMany, {'count': users.length});
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            text,
            style: TextStyle(fontSize: 12, color: ui.colors.mutedText),
          ),
        ),
      ),
    );
  }
}

/// The message box: grows with the text, calls [onTyping] as the user
/// types, and shows a file button when [onAttach] is given.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.onSend,
    this.onTyping,
    this.onAttach,
    this.editing,
    this.onCancelEdit,
    this.replyTo,
    this.onCancelReply,
  });

  final Future<void> Function(String text) onSend;
  final VoidCallback? onTyping;
  final VoidCallback? onAttach;
  final Message? editing;
  final VoidCallback? onCancelEdit;

  /// The message being answered: shows a "Replying to" bar.
  final Message? replyTo;
  final VoidCallback? onCancelReply;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void didUpdateWidget(ChatComposer old) {
    super.didUpdateWidget(old);
    final e = widget.editing;
    if (e != null && e.seq != old.editing?.seq) _text.text = e.text;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _text.text.trim();
    if (value.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      await widget.onSend(value);
      _text.clear();
    } catch (_) {
      // Kept in the box to try again.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ui = HibiraChatTheme.of(context);
    final c = ui.colors;
    final s = ui.strings;
    final editing = widget.editing != null;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _text,
      builder: (context, value, _) {
        final canSend = value.text.trim().isNotEmpty && !_busy;
        return Container(
          decoration: BoxDecoration(
            color: c.background,
            border: Border(top: BorderSide(color: c.border, width: 0.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (editing)
                Container(
                  color: c.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.editing,
                          style: TextStyle(fontSize: 12, color: c.mutedText),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          _text.clear();
                          widget.onCancelEdit?.call();
                        },
                        child: Text(
                          s.cancel,
                          style: TextStyle(fontSize: 12, color: c.accent),
                        ),
                      ),
                    ],
                  ),
                )
              else if (widget.replyTo case final r?)
                Container(
                  key: const ValueKey('chat-replying'),
                  color: c.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.replyingTo.replaceAll(
                                '{name}',
                                r.name ?? ui.displayName(r.sender ?? ''),
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: c.accent,
                              ),
                            ),
                            Text(
                              r.text.isEmpty
                                  ? (r.attachments.firstOrNull?.name ?? '')
                                  : r.text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: c.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: s.cancel,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.close, size: 16, color: c.mutedText),
                        onPressed: widget.onCancelReply,
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (widget.onAttach != null && !editing)
                      _RoundButton(
                        key: const ValueKey('chat-attach'),
                        label: s.attach,
                        color: c.surface,
                        onPressed: _busy ? null : widget.onAttach,
                        child: Icon(Icons.add, color: c.mutedText),
                      ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        constraints: const BoxConstraints(minHeight: 40),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: TextField(
                          key: const ValueKey('chat-input'),
                          controller: _text,
                          minLines: 1,
                          maxLines: 6,
                          cursorColor: c.accent,
                          style: TextStyle(color: c.text, fontSize: c.fontSize),
                          onChanged: (v) {
                            if (v.isNotEmpty && !editing) {
                              widget.onTyping?.call();
                            }
                          },
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: s.placeholder,
                            hintStyle: TextStyle(color: c.mutedText),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _RoundButton(
                      key: const ValueKey('chat-send'),
                      label: editing ? s.save : s.send,
                      color: canSend ? c.accent : c.surface,
                      onPressed: canSend ? _submit : null,
                      child: _busy
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: c.onAccent,
                              ),
                            )
                          : Icon(
                              editing ? Icons.check : Icons.arrow_upward,
                              size: 20,
                              color: canSend ? c.onAccent : c.mutedText,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.label,
    required this.color,
    required this.onPressed,
    required this.child,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    enabled: onPressed != null,
    child: Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(width: 40, height: 40, child: Center(child: child)),
      ),
    ),
  );
}

/// One conversation, ready to use: bubbles grouped by sender with day
/// separators (older pages load as the user scrolls up), "Seen", typing,
/// reactions, images and files, and a long-press menu to react, copy, edit,
/// delete, translate or report.
class ConversationView extends StatefulWidget {
  const ConversationView({
    super.key,
    required this.client,
    required this.conversationId,
    this.pageSize = 50,
    this.language,
    this.reactions = defaultChatReactions,
    this.onPickAttachment,
    this.onOpenAttachment,
    this.showNames,
    this.onForward,
    this.onOpenLink,
    this.pins = true,
  });

  final ChatClient client;
  final String conversationId;
  final int pageSize;

  /// Show messages translated into this language, and offer Translate.
  final String? language;

  /// The quick reactions on a long press.
  final List<String> reactions;

  /// Shows a file button: return the picked file (from file_picker or
  /// image_picker), or null when the user cancels.
  final Future<ChatUpload?> Function()? onPickAttachment;

  /// Opens a tapped attachment.
  final void Function(Attachment attachment)? onOpenAttachment;

  /// Senders' names above their messages (default: in groups of 3+).
  final bool? showNames;

  /// Offers Forward and gets the message; pick the target and call
  /// [ChatClient.forward] (default: no Forward).
  final void Function(Message message)? onForward;

  /// Opens a tapped link preview (e.g. with url_launcher).
  final void Function(String url)? onOpenLink;

  /// Offer Pin / Unpin and show the pinned bar at the top.
  final bool pins;

  @override
  State<ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends State<ConversationView> {
  late ChatConversation _conv;
  StreamSubscription<ChatConversationState>? _sub;
  Message? _editing;
  Message? _replyTo;
  List<Message> _pinned = const [];
  String _notice = '';
  int _readUpTo = 0;
  Timer? _noticeTimer;

  @override
  void initState() {
    super.initState();
    _open();
  }

  void _open() {
    _conv = widget.client.conversationView(
      widget.conversationId,
      pageSize: widget.pageSize,
    );
    if (widget.pins) {
      final id = widget.conversationId;
      widget.client.pins(id).then((list) {
        if (mounted && id == widget.conversationId) {
          setState(() => _pinned = mergePins(_pinned, list));
        }
      }, onError: (_) {});
    }
    _sub = _conv.changes.listen((s) {
      setState(() {
        if (widget.pins) _pinned = mergePins(_pinned, s.messages);
      });
      if (!s.loading && s.lastSeq > _readUpTo) {
        _readUpTo = s.lastSeq;
        _conv.markRead().catchError((_) {});
      }
    });
    _conv.start();
  }

  @override
  void didUpdateWidget(ConversationView old) {
    super.didUpdateWidget(old);
    if (old.client != widget.client ||
        old.conversationId != widget.conversationId) {
      _sub?.cancel();
      _conv.dispose();
      _readUpTo = 0;
      _editing = null;
      _replyTo = null;
      _pinned = const [];
      _open();
    }
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _sub?.cancel();
    _conv.dispose();
    super.dispose();
  }

  void _flash(String text) {
    _noticeTimer?.cancel();
    setState(() => _notice = text);
    _noticeTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _notice = '');
    });
  }

  Future<void> _attach() async {
    final file = await widget.onPickAttachment?.call();
    if (file == null) return;
    try {
      final a = await widget.client.upload(
        widget.conversationId,
        name: file.name,
        contentType: file.contentType,
        bytes: file.bytes,
      );
      await _conv.send('', attachments: [a]);
    } catch (_) {
      // Nothing was sent.
    }
  }

  @override
  Widget build(BuildContext context) {
    final ui = HibiraChatTheme.of(context);
    final c = ui.colors;
    final s = ui.strings;
    final st = _conv.state;
    Widget body;
    if (st.loading && st.messages.isEmpty) {
      body = Center(child: CircularProgressIndicator(color: c.accent));
    } else if (st.error != null && st.messages.isEmpty && !st.closed) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.loadError, style: TextStyle(color: c.mutedText)),
            TextButton(
              onPressed: _conv.refresh,
              child: Text(s.retry, style: TextStyle(color: c.accent)),
            ),
          ],
        ),
      );
    } else if (st.messages.isEmpty) {
      body = Center(
        child: Text(s.noMessages, style: TextStyle(color: c.mutedText)),
      );
    } else {
      body = _messages(ui, st);
    }
    return ColoredBox(
      color: c.background,
      child: Column(
        children: [
          if (_pinned.firstOrNull case final p?) _pinnedBar(ui, p),
          Expanded(child: body),
          ChatTypingIndicator(users: st.typing),
          if (_notice.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                _notice,
                style: TextStyle(fontSize: 12, color: c.mutedText),
              ),
            ),
          if (st.closed)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.border, width: 0.5)),
              ),
              child: Text(
                s.closed,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.mutedText),
              ),
            )
          else
            SafeArea(
              top: false,
              child: ChatComposer(
                editing: _editing,
                onTyping: _conv.typing,
                onAttach: widget.onPickAttachment == null ? null : _attach,
                onCancelEdit: () => setState(() => _editing = null),
                replyTo: _replyTo,
                onCancelReply: () => setState(() => _replyTo = null),
                onSend: (text) async {
                  final e = _editing;
                  if (e != null) {
                    await _conv.edit(e.seq, text);
                    setState(() => _editing = null);
                  } else {
                    await _conv.send(text, replyTo: _replyTo?.seq);
                    setState(() => _replyTo = null);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _messages(ChatUi ui, ChatConversationState st) {
    final me = widget.client.userId;
    final rows = chatRows(st.messages, ui.strings);
    final group =
        widget.showNames ?? (st.conversation?.members.length ?? 0) > 2;
    var seen = 0;
    for (final m in st.messages.reversed) {
      if (m.sender == me && !m.isDeleted) {
        if (st.readBy(m.seq, me).isNotEmpty) seen = m.seq;
        break;
      }
    }
    return ListView.builder(
      key: const ValueKey('chat-messages'),
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: rows.length + (st.loadingOlder ? 1 : 0),
      itemBuilder: (context, i) {
        if (i >= rows.length) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: CircularProgressIndicator(color: ui.colors.accent),
            ),
          );
        }
        if (i >= rows.length - 3 && st.hasOlder && !st.loadingOlder) {
          _conv.loadOlder();
        }
        final row = rows[i];
        return switch (row) {
          ChatDayRow(:final label) => _day(ui, label),
          ChatSystemRow(:final message) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Text(
              message.textFor(widget.language),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: ui.colors.mutedText),
            ),
          ),
          ChatMessageRow() => _bubble(
            ui,
            row,
            me: me,
            group: group,
            seen: row.message.seq == seen,
          ),
        };
      },
    );
  }

  Widget _pinnedBar(ChatUi ui, Message p) {
    final c = ui.colors;
    final s = ui.strings;
    final text = p.textFor(widget.language);
    return Container(
      key: const ValueKey('chat-pinned'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.border, width: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.push_pin, size: 16, color: c.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _pinned.length > 1
                      ? '${s.pinned} · ${_pinned.length}'
                      : s.pinned,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.accent,
                  ),
                ),
                Text(
                  text.isEmpty ? (p.attachments.firstOrNull?.name ?? '') : text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: c.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quote(ChatUi ui, Quote q, {required bool mine, required Color fg}) {
    final c = ui.colors;
    final s = ui.strings;
    return Container(
      key: ValueKey('quote-${q.seq}'),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: mine ? Colors.white.withValues(alpha: 0.15) : c.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: mine ? Colors.white.withValues(alpha: 0.6) : c.accent,
            width: 3,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: q.deleted
          ? Text(
              s.quoteDeleted,
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: fg.withValues(alpha: 0.7),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q.name ?? ui.displayName(q.sender ?? ''),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: mine ? fg : c.accent,
                  ),
                ),
                Text(
                  q.text.isEmpty
                      ? (q.attachment == null ? '' : '📎 ${q.attachment}')
                      : q.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: fg.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _linkCard(
    ChatUi ui,
    LinkPreview l, {
    required bool mine,
    required Color fg,
  }) {
    final c = ui.colors;
    final image = l.image;
    return GestureDetector(
      key: const ValueKey('link-card'),
      onTap: widget.onOpenLink == null ? null : () => widget.onOpenLink!(l.url),
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        constraints: const BoxConstraints(maxWidth: 260),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: mine ? Colors.white.withValues(alpha: 0.15) : c.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (image != null)
              Image.network(
                image,
                height: 120,
                width: 260,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (l.site case final site?)
                    Text(
                      site,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        color: fg.withValues(alpha: 0.7),
                      ),
                    ),
                  Text(
                    l.title ?? l.url,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                  if (l.description case final d?)
                    Text(
                      d,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: fg.withValues(alpha: 0.8),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _day(ChatUi ui, String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: ui.colors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, color: ui.colors.mutedText),
        ),
      ),
    ),
  );

  Widget _bubble(
    ChatUi ui,
    ChatMessageRow row, {
    required String me,
    required bool group,
    required bool seen,
  }) {
    final c = ui.colors;
    final s = ui.strings;
    final m = row.message;
    final mine = m.sender == me;
    final deleted = m.isDeleted;
    final fg = mine ? c.ownBubbleText : c.otherBubbleText;
    final lang = widget.language;
    final text = deleted ? s.deleted : m.textFor(lang);
    final translated =
        !deleted &&
        lang != null &&
        m.translations[lang] != null &&
        m.language != lang;
    final meta = [
      if (m.isPinned && !deleted) '📌',
      if (translated) s.translate,
      if (m.isEdited && !deleted) s.edited,
      chatClock(m.createdAt),
    ].join(' · ');
    final r = Radius.circular(c.radius);
    const small = Radius.circular(6);
    final shape = mine
        ? BorderRadius.only(
            topLeft: r,
            bottomLeft: r,
            topRight: row.first ? r : small,
            bottomRight: row.last ? r : small,
          )
        : BorderRadius.only(
            topRight: r,
            bottomRight: r,
            topLeft: row.first ? r : small,
            bottomLeft: row.last ? r : small,
          );
    final reactions = m.reactions.entries
        .where((e) => e.value.isNotEmpty)
        .toList();
    return Padding(
      padding: EdgeInsets.only(top: row.first ? 8 : 2),
      child: Row(
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!mine)
            SizedBox(
              width: 40,
              child: row.last
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: ChatAvatar(
                        userId: m.sender,
                        name: m.name,
                        size: 32,
                      ),
                    )
                  : null,
            ),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Column(
                crossAxisAlignment: mine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (group && row.first && !mine)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 2),
                      child: Text(
                        m.name ?? ui.displayName(m.sender ?? ''),
                        style: TextStyle(fontSize: 12, color: c.mutedText),
                      ),
                    ),
                  GestureDetector(
                    key: ValueKey('message-${m.seq}'),
                    onLongPress: deleted
                        ? null
                        : () => _menu(context, ui, m, mine: mine),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: deleted
                            ? null
                            : (mine ? c.ownBubble : c.otherBubble),
                        border: deleted ? Border.all(color: c.border) : null,
                        borderRadius: shape,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!deleted && m.forwarded != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: Text(
                                '↪ ${s.forwardedFrom.replaceAll('{name}', m.forwarded!.name ?? ui.displayName(m.forwarded!.sender ?? ''))}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  color: mine
                                      ? Colors.white.withValues(alpha: 0.75)
                                      : c.mutedText,
                                ),
                              ),
                            ),
                          if (!deleted && m.replyTo != null)
                            _quote(ui, m.replyTo!, mine: mine, fg: fg),
                          for (final a in m.attachments)
                            _attachment(ui, a, mine: mine, fg: fg),
                          if (text.isNotEmpty)
                            Text(
                              text,
                              style: TextStyle(
                                color: deleted ? c.mutedText : fg,
                                fontSize: c.fontSize,
                                fontStyle: deleted
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                              ),
                            ),
                          if (!deleted && m.links.isNotEmpty)
                            _linkCard(ui, m.links.first, mine: mine, fg: fg),
                          const SizedBox(height: 2),
                          Align(
                            alignment: Alignment.centerRight,
                            widthFactor: 1,
                            child: Text(
                              meta,
                              style: TextStyle(
                                fontSize: 11,
                                color: mine && !deleted
                                    ? Colors.white.withValues(alpha: 0.75)
                                    : c.mutedText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (reactions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          for (final e in reactions)
                            _chip(ui, e.key, e.value, me, m.seq),
                        ],
                      ),
                    ),
                  if (seen)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        s.seen,
                        style: TextStyle(fontSize: 12, color: c.mutedText),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    ChatUi ui,
    String emoji,
    List<String> users,
    String me,
    int seq,
  ) {
    final c = ui.colors;
    final mine = users.contains(me);
    return Semantics(
      button: true,
      label: '$emoji ${users.length}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => _conv.toggleReaction(seq, emoji).ignore(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: mine ? c.accent.withValues(alpha: 0.13) : c.surface,
            border: Border.all(color: mine ? c.accent : c.border),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$emoji ${users.length}',
            style: TextStyle(fontSize: 13, color: c.text),
          ),
        ),
      ),
    );
  }

  Widget _attachment(
    ChatUi ui,
    Attachment a, {
    required bool mine,
    required Color fg,
  }) {
    final c = ui.colors;
    final url = a.url;
    void open() => widget.onOpenAttachment?.call(a);
    if (a.contentType.startsWith('image/') && url != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: GestureDetector(
          onTap: open,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              url,
              width: 220,
              height: 160,
              fit: BoxFit.cover,
              semanticLabel: a.name,
              errorBuilder: (_, _, _) =>
                  Container(width: 220, height: 160, color: c.surface),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: GestureDetector(
        onTap: open,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: mine ? Colors.white.withValues(alpha: 0.35) : c.border,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '📎 ${a.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: fg, fontSize: 14),
          ),
        ),
      ),
    );
  }

  Future<void> _menu(
    BuildContext context,
    ChatUi ui,
    Message m, {
    required bool mine,
  }) async {
    final c = ui.colors;
    final s = ui.strings;
    final lang = widget.language;
    final forward = widget.onForward;
    final actions = <(String, VoidCallback, bool)>[
      if (!_conv.state.closed)
        (
          s.reply,
          () => setState(() {
            _editing = null;
            _replyTo = m;
          }),
          false,
        ),
      if (m.text.isNotEmpty)
        (
          s.copy,
          () => Clipboard.setData(ClipboardData(text: m.textFor(lang))),
          false,
        ),
      if (forward != null) (s.forward, () => forward(m), false),
      if (widget.pins)
        (
          m.isPinned ? s.unpin : s.pin,
          () => _conv.pin(m.seq, on: !m.isPinned).ignore(),
          false,
        ),
      if (mine && m.forwarded == null)
        (
          s.edit,
          () => setState(() {
            _replyTo = null;
            _editing = m;
          }),
          false,
        ),
      if (lang != null && m.language != lang && m.translations[lang] == null)
        (s.translate, () => _conv.translate(m.seq, lang).ignore(), false),
      if (!mine)
        (
          s.report,
          () => widget.client
              .report(widget.conversationId, m.seq)
              .then((_) => _flash(s.reported), onError: (_) {}),
          false,
        ),
      if (mine) (s.delete, () => _conv.delete(m.seq).ignore(), true),
    ];
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.background,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (final e in widget.reactions)
                      Semantics(
                        button: true,
                        label: '${s.react} $e',
                        excludeSemantics: true,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            Navigator.pop(sheet);
                            _conv.toggleReaction(m.seq, e).ignore();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Text(
                              e,
                              style: const TextStyle(fontSize: 28),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Divider(height: 0.5, color: c.border),
              for (final (label, act, danger) in actions)
                ListTile(
                  title: Text(
                    label,
                    style: TextStyle(color: danger ? c.danger : c.text),
                  ),
                  onTap: () {
                    Navigator.pop(sheet);
                    act();
                  },
                ),
              ListTile(
                title: Text(
                  s.cancel,
                  style: TextStyle(
                    color: c.mutedText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => Navigator.pop(sheet),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Searches one conversation's messages; [onSelect] gets the tapped result.
class MessageSearch extends StatefulWidget {
  const MessageSearch({
    super.key,
    required this.client,
    required this.conversationId,
    this.onSelect,
  });

  final ChatClient client;
  final String conversationId;
  final void Function(Message message)? onSelect;

  @override
  State<MessageSearch> createState() => _MessageSearchState();
}

class _MessageSearchState extends State<MessageSearch> {
  final _q = TextEditingController();
  List<Message>? _hits;
  bool _busy = false;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final v = _q.text.trim();
    if (v.isEmpty) {
      setState(() => _hits = null);
      return;
    }
    setState(() => _busy = true);
    List<Message> hits;
    try {
      hits = (await widget.client.search(widget.conversationId, v)).messages;
    } catch (_) {
      hits = const [];
    }
    if (mounted) {
      setState(() {
        _hits = hits;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ui = HibiraChatTheme.of(context);
    final c = ui.colors;
    final s = ui.strings;
    final hits = _hits;
    return ColoredBox(
      color: c.background,
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextField(
              key: const ValueKey('chat-search'),
              controller: _q,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _run(),
              cursorColor: c.accent,
              style: TextStyle(color: c.text, fontSize: c.fontSize),
              decoration: InputDecoration(
                hintText: s.searchPlaceholder,
                hintStyle: TextStyle(color: c.mutedText),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          if (_busy) LinearProgressIndicator(color: c.accent, minHeight: 2),
          if (hits != null && hits.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(s.noResults, style: TextStyle(color: c.mutedText)),
            ),
          Expanded(
            child: ListView.separated(
              itemCount: hits?.length ?? 0,
              separatorBuilder: (_, _) =>
                  Divider(height: 0.5, thickness: 0.5, color: c.border),
              itemBuilder: (context, i) {
                final m = hits![i];
                return InkWell(
                  key: ValueKey('search-${m.seq}'),
                  onTap: () => widget.onSelect?.call(m),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.name ?? ui.displayName(m.sender ?? ''),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: c.text,
                                ),
                              ),
                            ),
                            Text(
                              chatClock(m.createdAt),
                              style: TextStyle(
                                fontSize: 12,
                                color: c.mutedText,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          m.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: c.mutedText),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
