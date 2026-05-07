// In e:\life_copilot\frontend_flutter\lib\api_service.dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';

class ApiService {
  // --- CRITICAL CHANGE HERE ---
  // Use 10.0.2.2 for the Android Emulator to connect to your computer's localhost.
  // If using a physical device, replace this with your computer's network IP.
  final String _baseUrl = "http://192.168.1.5:8000"; 

  Future<Map<String, dynamic>> sendMessage(String text, String sessionId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not authenticated");
    }

    final idToken = await user.getIdToken(true);

    final response = await http.post(
      Uri.parse('$_baseUrl/chat'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $idToken',
      },
      body: jsonEncode({
        'text': text,
        'session_id': sessionId,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print('Failed to send message: ${response.statusCode} ${response.reasonPhrase}');
      print('Response body: ${response.body}');
      throw Exception('Failed to get response from assistant');
    }
  }
}