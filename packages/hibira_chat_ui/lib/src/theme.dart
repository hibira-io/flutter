import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'strings.dart';

/// The colours and shapes of the chat UI. Start from [ChatColors.light] or
/// [ChatColors.dark].
@immutable
class ChatColors {
  const ChatColors({
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.text,
    required this.mutedText,
    required this.border,
    required this.ownBubble,
    required this.ownBubbleText,
    required this.otherBubble,
    required this.otherBubbleText,
    required this.danger,
    this.radius = 18,
    this.fontSize = 16,
  });

  final Color accent;
  final Color onAccent;
  final Color background;
  final Color surface;
  final Color text;
  final Color mutedText;
  final Color border;
  final Color ownBubble;
  final Color ownBubbleText;
  final Color otherBubble;
  final Color otherBubbleText;
  final Color danger;
  final double radius;
  final double fontSize;

  /// The default light colours (the same values as the other Hibira Chat UI kits).
  static const light = ChatColors(
    accent: Color(0xFF2F6FED),
    onAccent: Color(0xFFFFFFFF),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF2F3F5),
    text: Color(0xFF16181D),
    mutedText: Color(0xFF6B7280),
    border: Color(0xFFE5E7EB),
    ownBubble: Color(0xFF2F6FED),
    ownBubbleText: Color(0xFFFFFFFF),
    otherBubble: Color(0xFFF2F3F5),
    otherBubbleText: Color(0xFF16181D),
    danger: Color(0xFFD93036),
  );

  /// The default dark colours.
  static const dark = ChatColors(
    accent: Color(0xFF5B8CFF),
    onAccent: Color(0xFFFFFFFF),
    background: Color(0xFF0F1115),
    surface: Color(0xFF1C1F26),
    text: Color(0xFFF3F4F6),
    mutedText: Color(0xFF9CA3AF),
    border: Color(0xFF2A2E37),
    ownBubble: Color(0xFF3A6FF0),
    ownBubbleText: Color(0xFFFFFFFF),
    otherBubble: Color(0xFF1C1F26),
    otherBubbleText: Color(0xFFF3F4F6),
    danger: Color(0xFFFF6369),
  );

  ChatColors copyWith({
    Color? accent,
    Color? onAccent,
    Color? background,
    Color? surface,
    Color? text,
    Color? mutedText,
    Color? border,
    Color? ownBubble,
    Color? ownBubbleText,
    Color? otherBubble,
    Color? otherBubbleText,
    Color? danger,
    double? radius,
    double? fontSize,
  }) => ChatColors(
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    text: text ?? this.text,
    mutedText: mutedText ?? this.mutedText,
    border: border ?? this.border,
    ownBubble: ownBubble ?? this.ownBubble,
    ownBubbleText: ownBubbleText ?? this.ownBubbleText,
    otherBubble: otherBubble ?? this.otherBubble,
    otherBubbleText: otherBubbleText ?? this.otherBubbleText,
    danger: danger ?? this.danger,
    radius: radius ?? this.radius,
    fontSize: fontSize ?? this.fontSize,
  );
}

/// Theme, strings and how users are shown, for every chat widget below it.
class HibiraChatTheme extends InheritedWidget {
  /// - [colors]: [ChatColors.light] / [ChatColors.dark] by default, following
  ///   the platform brightness.
  /// - [locale]: picks the built-in strings (en, zh-TW, zh-CN, ja, ko, th, vi).
  /// - [strings]: replaces them.
  /// - [displayName]: how a user ID is shown (your own user data).
  /// - [avatarUrl]: a picture for a user ID, or null for initials.
  const HibiraChatTheme({
    super.key,
    this.colors,
    this.locale,
    this.strings,
    this.displayName,
    this.avatarUrl,
    required super.child,
  });

  final ChatColors? colors;
  final String? locale;
  final ChatStrings? strings;
  final String Function(String userId)? displayName;
  final String? Function(String userId)? avatarUrl;

  static HibiraChatTheme? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HibiraChatTheme>();

  /// The resolved configuration for [context] (defaults without a theme).
  static ChatUi of(BuildContext context) {
    final t = _of(context);
    final dark =
        MediaQuery.maybePlatformBrightnessOf(context) == ui.Brightness.dark;
    final locale =
        t?.locale ?? Localizations.maybeLocaleOf(context)?.toLanguageTag();
    return ChatUi(
      colors: t?.colors ?? (dark ? ChatColors.dark : ChatColors.light),
      strings: t?.strings ?? ChatStrings.forLocale(locale),
      locale: locale,
      displayName: t?.displayName ?? (id) => id,
      avatarUrl: t?.avatarUrl ?? (_) => null,
    );
  }

  @override
  bool updateShouldNotify(HibiraChatTheme old) =>
      colors != old.colors ||
      locale != old.locale ||
      strings != old.strings ||
      displayName != old.displayName ||
      avatarUrl != old.avatarUrl;
}

/// What [HibiraChatTheme.of] returns.
class ChatUi {
  const ChatUi({
    required this.colors,
    required this.strings,
    required this.locale,
    required this.displayName,
    required this.avatarUrl,
  });

  final ChatColors colors;
  final ChatStrings strings;
  final String? locale;
  final String Function(String userId) displayName;
  final String? Function(String userId) avatarUrl;
}
