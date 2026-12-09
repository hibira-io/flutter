import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
// Material still ships with every Flutter SDK this package supports (3.32+);
// package:material_ui is only its new home from 3.47 on.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import 'options.dart';

/// Opens and shows the chat.
abstract final class HibiraLiveChat {
  /// Pushes the chat full screen; it pops itself when the visitor closes it.
  static Future<void> open(
    BuildContext context,
    LiveChatOptions options, {
    ValueChanged<LiveChatEvent>? onEvent,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => LiveChatView(options: options, onEvent: onEvent),
      ),
    );
  }
}

/// The chat in a web view, for your own route or layout. It pops the
/// route when the visitor closes the chat, unless [popOnClose] is false.
class LiveChatView extends StatefulWidget {
  const LiveChatView({
    super.key,
    required this.options,
    this.onEvent,
    this.popOnClose = true,
  });

  final LiveChatOptions options;
  final ValueChanged<LiveChatEvent>? onEvent;
  final bool popOnClose;

  @override
  State<LiveChatView> createState() => _LiveChatViewState();
}

class _LiveChatViewState extends State<LiveChatView> {
  late final WebViewController _web;

  @override
  void initState() {
    super.initState();
    final o = widget.options;
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('HibiraApp', onMessageReceived: _onMessage)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (r) {
            final link = Uri.tryParse(r.url);
            if (link == null || !r.isMainFrame || o.staysInChat(link)) {
              return NavigationDecision.navigate;
            }
            launchUrl(link, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          },
        ),
      );
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final android = _web.platform as AndroidWebViewController;
      android.setOnShowFileSelector(_pickFiles);
    }
    final lang = WidgetsBinding.instance.platformDispatcher.locale
        .toLanguageTag();
    _web.loadRequest(o.url(deviceLanguage: lang));
  }

  // Photos and files on Android (iOS shows its own picker).
  Future<List<String>> _pickFiles(FileSelectorParams params) async {
    final files = params.mode == FileSelectorMode.openMultiple
        ? await openFiles()
        : [?await openFile()];
    return files.map((f) => Uri.file(f.path).toString()).toList();
  }

  void _onMessage(JavaScriptMessage m) {
    final e = LiveChatEvent.parse(m.message);
    if (e == null) return;
    widget.onEvent?.call(e);
    if (e is LiveChatClose && widget.popOnClose && mounted) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(child: WebViewWidget(controller: _web)),
    );
  }
}
