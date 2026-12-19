import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../models/chat_message.dart';

class ApiService {
  // Remembers things like "the last shop we talked about"
  Map<String, dynamic> _context = {};

  // Groups all messages of one assistant session (used for chat logs and carts)
  final String _sessionId = DateTime.now().microsecondsSinceEpoch.toString();

  Future<ChatMessage> sendMessage(String text) async {
    try {
      final res = await http
          .post(
            Uri.parse('${AppConfig.baseUrl}/chat/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'text': text,
              'lat': AppConfig.lat,
              'lng': AppConfig.lng,
              'context': _context,
              'session_id': _sessionId,
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (res.statusCode != 200) {
        return ChatMessage(
          text: 'Server error (${res.statusCode}).',
          isUser: false,
        );
      }

      final data = jsonDecode(res.body);
      _context = Map<String, dynamic>.from(data['context'] ?? {});
      return ChatMessage(
        text: data['reply'] ?? '',
        isUser: false,
        cards: List<Map<String, dynamic>>.from(data['cards'] ?? []),
      );
    } catch (e) {
      return ChatMessage(
        text: 'Could not reach the assistant. Is the server running?',
        isUser: false,
      );
    }
  }
}
