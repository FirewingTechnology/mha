import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  final openAIApiKey = const String.fromEnvironment('OPENAI_API_KEY');

  try {
    final response = await dio.post(
      'https://api.openai.com/v1/chat/completions',
      options: Options(
        headers: {
          'Authorization': 'Bearer $openAIApiKey',
          'Content-Type': 'application/json',
        },
      ),
      data: {
        'model': 'gpt-4o',
        'messages': [
          {'role': 'system', 'content': 'Test system prompt'},
          {'role': 'assistant', 'content': 'Hello!'},
          {'role': 'user', 'content': 'Hi there'},
        ],
        'temperature': 0.7,
        'max_tokens': 1024,
      },
    );
    print('OpenAI OK: ${response.statusCode}');
  } on DioException catch (e) {
    print('OpenAI Error Type: ${e.type}');
    print('OpenAI Error Msg: ${e.message}');
    print('OpenAI Error Resp: ${e.response?.statusCode} - ${e.response?.data}');
  }
}
