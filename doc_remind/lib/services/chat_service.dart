import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  // 🔐 এখানে তোমার NEW API KEY বসাও
  static const String apiKey = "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";

  static Future<String> sendMessage(String message) async {
    final url = Uri.parse("https://openrouter.ai/api/v1/chat/completions");

    try {
      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $apiKey",
          "Content-Type": "application/json",
          "HTTP-Referer": "https://yourapp.com",
          "X-Title": "Doc Remind App"
        },
        body: jsonEncode({
          "model": "mistralai/mixtral-8x7b-instruct",
          "messages": [
            {
              "role": "system",
              "content":
                  "You are a helpful medical assistant. Give safe and simple answers."
            },
            {
              "role": "user",
              "content": message
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        return "Error: ${response.statusCode}\n${response.body}";
      }
    } catch (e) {
      return "Network Error: $e";
    }
  }
}