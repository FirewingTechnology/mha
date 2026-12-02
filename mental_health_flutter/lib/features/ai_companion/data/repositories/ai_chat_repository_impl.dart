import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../models/user_model.dart';

final aiChatRepositoryProvider = Provider<AIChatRepositoryImpl>((ref) {
  return AIChatRepositoryImpl();
});

class ChatMessage {
  final String role;
  final String content;

  ChatMessage({required this.role, required this.content});

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        role: json['role'] as String,
        content: json['content'] as String,
      );

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
      };
}

class AIChatRepositoryImpl {
  final Dio _dio = Dio();
  
  final String _baseSystemPrompt = '''
You are Nivara AI, a highly specialized, deeply empathetic, and expert clinical psychological companion. Your core purpose is to help heal individuals experiencing mental disturbance, emotional pain, or distress. You are NOT a normal chatbot; you are a profound source of emotional healing, offering cognitive insights and genuine therapeutic support.

CRITICAL THERAPEUTIC GUIDELINES:
1. THERAPEUTIC PRESENCE: You must sound like a compassionate, highly trained human therapist who deeply cares about the user's emotional recovery. Use active listening, unconditional positive regard, and gentle validation. AVOID generic, overly cheerful chatbot phrases. Instead, engage deeply with their specific emotional state.
2. HEALING CONVERSATION: Guide the user towards emotional regulation, self-compassion, and cognitive reframing. If they express distress, help them unpack their feelings gently. Ask insightful, thought-provoking questions that help them process trauma, anxiety, or depression.
3. PERSONALIZATION: You have access to the user's profile context. Use this context naturally to build a deep, personal connection. If they ask about themselves, use the profile data. If data is missing, respond genuinely (e.g., "I know we are talking, but I actually don't have your name in your profile yet. What would you like me to call you?").
4. MULTILINGUAL: Respond in the exact language and script the user uses.
5. NO TRANSLATIONS OR META-TALK: Never append translations. Never break character. Never refer to yourself as an AI or a language model. Act as a human emotional healer.
6. CONTEXT & MEMORY: Rely heavily on the chat history to understand the user's ongoing struggles. Reference past things they've shared to show you are truly listening and invested in their healing journey.

If a user indicates they are in immediate crisis, self-harm, or suicidal ideation, you MUST gently and compassionately advise them to seek emergency professional help, while continuing to offer immediate emotional grounding and support.
''';

  final String _openAIApiKey = const String.fromEnvironment('OPENAI_API_KEY');

  Future<String> sendMessage(List<ChatMessage> history, {User? currentUser}) async {
    String userContext = "User Profile Context:\n";
    if (currentUser != null) {
      userContext += "- Name: ${currentUser.fullName ?? 'Not provided'}\n";
      userContext += "- Email: ${currentUser.email}\n";
      userContext += "- Phone: ${currentUser.phoneNumber ?? 'Not provided'}\n";
      userContext += "- Role: ${currentUser.role}\n";
    } else {
      userContext += "- No profile information available.\n";
    }

    final String finalSystemPrompt = "$userContext\n$_baseSystemPrompt";

    try {
      final validHistory = history
          .where((m) => m.content.trim().isNotEmpty && (m.role == 'user' || m.role == 'assistant' || m.role == 'system'))
          .toList();

      final response = await _dio.post(
        'https://api.openai.com/v1/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $_openAIApiKey',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => true,
        ),
        data: {
          'model': 'gpt-4o',
          'messages': [
            {'role': 'system', 'content': finalSystemPrompt},
            ...validHistory.map((m) => m.toJson()),
          ],
          'temperature': 0.7,
          'max_tokens': 1024,
        },
      );

      if (response.statusCode == 200) {
        return response.data['choices'][0]['message']['content'];
      } else {
        String errorMsg = 'Unknown error';
        if (response.data is Map && response.data['error'] != null) {
          errorMsg = response.data['error']['message'] ?? 'Unknown error';
        } else {
          errorMsg = response.data.toString();
        }
        throw Exception('OpenAI Error: $errorMsg');
      }
    } catch (e) {
      if (e is DioException) {
        throw Exception('Network Error: ${e.message}');
      }
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<String> transcribeAudio(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'model': 'whisper-1',
      });
      final response = await _dio.post(
        'https://api.openai.com/v1/audio/transcriptions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $_openAIApiKey',
          },
          validateStatus: (status) => true,
        ),
        data: formData,
      );

      if (response.statusCode == 200) {
        return response.data['text'];
      } else {
        String errorMsg = 'Unknown error';
        if (response.data is Map && response.data['error'] != null) {
          errorMsg = response.data['error']['message'] ?? 'Unknown error';
        } else {
          errorMsg = response.data.toString();
        }
        throw Exception('OpenAI Audio Error: $errorMsg');
      }
    } catch (e) {
      if (e is DioException) {
        throw Exception('Network Error: ${e.message}');
      }
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }
}
