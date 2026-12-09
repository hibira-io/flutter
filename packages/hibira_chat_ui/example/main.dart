// A chat tab with the Hibira Chat UI kit. Your server provides the user
// token (an HS256 JWT signed with the app secret) and the realtime client is
// signed in as the same user.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:hibira/hibira.dart';
import 'package:hibira_chat_ui/hibira_chat_ui.dart';

late final ChatClient chat;

Future<void> main() async {
  final realtime = HibiraClient(
    'YOUR_APP_KEY',
    options: HibiraOptions(
      userAuthEndpoint: Uri.parse('https://api.example.com/pusher/user-auth'),
    ),
  );
  await realtime.connect();
  realtime.signIn();
  chat = ChatClient(
    appId: 'YOUR_APP_ID',
    token: () async => 'a user token from your server',
    realtime: realtime,
  );
  runApp(const MaterialApp(home: Chats()));
}

class Chats extends StatelessWidget {
  const Chats({super.key});

  @override
  Widget build(BuildContext context) => HibiraChatTheme(
    displayName: (id) => id,
    child: Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: ConversationList(
        client: chat,
        onSelect: (c) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => HibiraChatTheme(
              child: Scaffold(
                appBar: AppBar(title: Text(c.name ?? c.id)),
                body: ConversationView(client: chat, conversationId: c.id),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
