import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  final apiKey = '4c210cdbd3593a1ef8fd113aa86c569271bc99b20a008343fdc8988d1629bdc3';
  final voiceId = 'iAnVYvfmPCQFiUJbHpdY';

  try {
    final response = await dio.post(
      'https://api.elevenlabs.io/v1/text-to-speech/$voiceId',
      options: Options(
        headers: {
          'xi-api-key': apiKey,
          'Content-Type': 'application/json',
          'Accept': 'audio/mpeg',
        },
      ),
      data: {
        'text': '',
        'model_id': 'eleven_multilingual_v2',
        'voice_settings': {
          'stability': 0.5,
          'similarity_boost': 0.75,
        }
      },
    );
    print('ElevenLabs OK: ${response.statusCode}');
  } on DioException catch (e) {
    print('ElevenLabs Error: ${e.message}');
    print('Error code: ${e.response?.statusCode}');
  }
}
