import 'package:chat_ap_with_websocket/auth_provider.dart';
import 'package:chat_ap_with_websocket/chat_provider.dart'; // Add this import
import 'package:chat_ap_with_websocket/chat_screen.dart';
import 'package:chat_ap_with_websocket/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()), // Add this line
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat App',
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginScreen(),
        '/chat':
            (context) => ChangeNotifierProvider(
              create: (_) => ChatProvider(),
              child: ChatScreen(),
            ),
      },
    );
  }
}
