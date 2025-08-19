import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/auth_screen.dart';
import 'screens/chat_screen.dart';
import 'firebase_options.dart';
import 'package:geolocator/geolocator.dart'; // Added

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    print('Failed to load .env file: $e');
  }
  await _requestLocationPermission(); // Added
  runApp(const FarmerSupportChatbot());
}

Future<void> _requestLocationPermission() async {
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    print('Location permissions are permanently denied.');
  }
}

class FarmerSupportChatbot extends StatelessWidget {
  const FarmerSupportChatbot({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farmer Support Chatbot',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const AuthScreen(),
      routes: {'/chat': (context) => const ChatScreen()},
    );
  }
}
