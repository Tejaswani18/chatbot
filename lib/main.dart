import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/auth_screen.dart';
import 'screens/chat_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  try {
    await dotenv.load(fileName: "assets/.env");
  } catch (e) {
    print('Failed to load .env file: $e');
  }
  runApp(const FarmerSupportChatbot());
}

class FarmerSupportChatbot extends StatelessWidget {
  const FarmerSupportChatbot({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farmer Support Chatbot',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.transparent,
      ),
      home: const AuthScreen(),
      routes: {'/chat': (context) => const ChatScreen()},
    );
  }
}
