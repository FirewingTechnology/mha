import 'package:http/http.dart' as http;

void main() async {
  final urls = [
    'https://mental-health-backend-5mt2.onrender.com/api-docs',
    'https://mental-health-backend-5mt2.onrender.com/docs',
    'https://mental-health-backend-5mt2.onrender.com/openapi.json',
    'https://mental-health-backend-5mt2.onrender.com/api/openapi.json',
  ];
  for (var url in urls) {
    try {
      final res = await http.get(Uri.parse(url));
      print('URL: $url -> ${res.statusCode}');
    } catch(e) {}
  }
}
