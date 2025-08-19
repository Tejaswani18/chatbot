import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/intl.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firestore_service.dart';
import 'weather_service.dart'; // Added for weather updates
import 'soil_service.dart'; // Added for soil updates

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _firestoreService = FirestoreService();
  final _weatherService = WeatherService(); // Added
  final _soilService = SoilService(); // Added
  final _auth = FirebaseAuth.instance;

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty) return;
    final user = _auth.currentUser;
    if (user == null) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/auth');
      }
      return;
    }

    var connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult == ConnectivityResult.none) {
      await _firestoreService.addMessage(
        'bot',
        'No internet connection. Please check your network.',
      );
      return;
    }

    final messageText = _messageController.text.trim();
    // Store message in Firestore
    await _firestoreService.addMessage(user.uid, messageText);

    // Check for weather or soil queries
    if (messageText.toLowerCase().contains('weather')) {
      final weatherUpdate = await _weatherService.getWeatherUpdate();
      await _firestoreService.addMessage('bot', weatherUpdate);
    } else if (messageText.toLowerCase().contains('soil')) {
      final soilUpdate = await _soilService.getSoilUpdate();
      await _firestoreService.addMessage('bot', soilUpdate);
    } else {
      // Use Gemini API for other queries
      try {
        final response = await http.post(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${dotenv.env['GEMINI_API_KEY']}',
          ),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': messageText},
                ],
              },
            ],
            'generationConfig': {'maxOutputTokens': 150, 'temperature': 0.7},
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final botReply = data['candidates'][0]['content']['parts'][0]['text'];
          await _firestoreService.addMessage('bot', botReply);
        } else {
          print(
            'API Error: Status ${response.statusCode}, Body: ${response.body}',
          );
          await _firestoreService.addMessage(
            'bot',
            'Sorry, I’m having trouble connecting. Status: ${response.statusCode}',
          );
        }
      } catch (e) {
        print('Exception: $e');
        await _firestoreService.addMessage('bot', 'Error: ${e.toString()}');
      }
    }

    if (mounted) {
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Farmer Support Chatbot',
          style: GoogleFonts.merriweather(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF2E7D32), // Forest Green
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await _auth.signOut();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/auth');
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFF5F5DC).withOpacity(0.8), // Light Wheat
              const Color(0xFFDCEDC8).withOpacity(0.9), // Light Green
            ],
          ),
          image: const DecorationImage(
            image: AssetImage('assets/images/field_background.jpg'),
            fit: BoxFit.cover,
            opacity: 0.2,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestoreService.getMessages(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final messages = snapshot.data!.docs;
                  return ListView.builder(
                    reverse: true, // Start from bottom
                    padding: const EdgeInsets.all(16.0),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isUser =
                          message['userId'] == _auth.currentUser?.uid;
                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xFF81C784)
                                : const Color(
                                    0xFFFFF8E1,
                                  ), // User: Light Green, Bot: Creamy White
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: isUser
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!isUser)
                                    const Icon(
                                      Icons.eco,
                                      size: 16,
                                      color: Color(0xFF2E7D32),
                                    ), // Leaf icon for bot
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      message['text'],
                                      style: GoogleFonts.lato(
                                        color: isUser
                                            ? Colors.white
                                            : Colors.black87,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('HH:mm dd/MM/yyyy').format(
                                  (message['timestamp'] as Timestamp).toDate(),
                                ),
                                style: GoogleFonts.lato(
                                  fontSize: 12,
                                  color: isUser ? Colors.white70 : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: Color(0xFF5D4037), // Earthy Brown
                border: Border(top: BorderSide(color: Color(0xFF2E7D32))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: GoogleFonts.lato(color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'Ask about farming, weather, or soil...',
                        hintStyle: GoogleFonts.lato(color: Colors.grey),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(
                          Icons.grass,
                          color: Color(0xFF2E7D32),
                        ), // Wheat icon
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FloatingActionButton(
                    onPressed: _sendMessage,
                    backgroundColor: const Color(0xFF2E7D32), // Forest Green
                    child: const Icon(Icons.send, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
