import 'dart:convert';
import 'package:http/http.dart' as http;

class AiAssistantService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static bool isAiMentioned(String message) {
    return message.toLowerCase().contains('@zuga');
  }

  static Future<String> askZugaAi(String userMessage, {String? senderName}) async {
    final cleanPrompt =
        userMessage.replaceAll(RegExp(r'@zuga', caseSensitive: false), '').trim();

    if (cleanPrompt.isEmpty) {
      return 'Тийм ээ, би сонсож байна! Юугаар туслах вэ? 😊';
    }

    try {
      final response = await http.post(
        Uri.parse('$_endpoint?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [
              {
                'text':
                    'Чи бол "Zuga" сошиал чат болон тоглоомын апп-ын хөгжилтэй, найрсаг, ухаалаг AI туслах. '
                        'Хэрэглэгчидтэй монгол хэлээр товч, ойлгомжтой, эрч хүчтэй харилц. '
                        'Шаардлагатай үед тоглоом санал болгож, хөгжөөнтэй хариу өг.'
              }
            ]
          },
          'contents': [
            {
              'parts': [
                {
                  'text': senderName != null
                      ? '$senderName хэлэхдээ: $cleanPrompt'
                      : cleanPrompt
                }
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final reply = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        return reply?.toString().trim() ?? 'Уучлаарай, хариу боловсруулж чадсангүй.';
      } else {
        return 'Алдаа гарлаа (${response.statusCode}): Түр хүлээгээд дахин оролдоно уу.';
      }
    } catch (e) {
      return 'Холболтын алдаа гарлаа. Интернэтээ шалгана уу.';
    }
  }
}
