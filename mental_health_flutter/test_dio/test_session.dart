import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  final url = 'https://mental-health-backend-5mt2.onrender.com/live_sessions/start';

  try {
    final response = await dio.post(
      url,
      options: Options(
        validateStatus: (status) => true,
      ),
      data: {
        'expertId': '123',
        'sessionType': 'chat',
        'ratePerMinute': 10.0,
        'expertRole': 'psychiatrist',
      },
    );
    print('Response Code: ${response.statusCode}');
    print('Response Data: ${response.data}');
  } catch (e) {
    print('Error: $e');
  }
}
