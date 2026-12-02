import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final baseUrl = 'https://mental-health-backend-5mt2.onrender.com';
  
  // 1. Register a test user
  final regData = {
    'email': 'testuser_${DateTime.now().millisecondsSinceEpoch}@example.com',
    'username': 'testuser_${DateTime.now().millisecondsSinceEpoch}',
    'password': 'Password123!',
    'fullName': 'Test User',
    'phoneNumber': '1234567890',
    'role': 'user'
  };
  
  var res = await http.post(
    Uri.parse('$baseUrl/api/register'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(regData)
  );
  
  print('Register: ${res.statusCode} ${res.body}');
  
  // 2. Login
  res = await http.post(
    Uri.parse('$baseUrl/api/login'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'username': regData['username'],
      'password': regData['password'],
      'role': regData['role']
    })
  );
  
  print('Login: ${res.statusCode} ${res.body}');
  if (res.statusCode != 200) return;
  
  var body = jsonDecode(res.body);
  if (body['data'] != null) {
      body = body['data'];
  }
  
  final token = body['accessToken'] ?? body['access_token'];
  print('Token: $token');
  
  // 3. Test payloads for live_sessions/start
  final payloads = [
    {
      'expertId': '123',
      'sessionType': 'chat',
      'ratePerMinute': 10.0,
      'expertRole': 'psychiatrist',
    },
    {
      'expert_id': '123',
      'session_type': 'chat',
      'rate_per_minute': 10.0,
      'expert_role': 'psychiatrist',
    },
    {
      'expert_id': '123',
      'session_type': 'chat',
    },
    {
      'expertId': '123',
      'sessionType': 'chat',
    },
    {
      'doctorId': '123',
      'sessionType': 'chat',
    },
    {
      'patientId': body['userId'],
      'expertId': '123',
      'sessionType': 'chat',
    }
  ];
  
  for (var i = 0; i < payloads.length; i++) {
    print('Testing payload ${i + 1}: ${payloads[i]}');
    final startRes = await http.post(
      Uri.parse('$baseUrl/live_sessions/start'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: jsonEncode(payloads[i])
    );
    print('Result: ${startRes.statusCode} ${startRes.body}');
    if (startRes.statusCode == 200 || startRes.statusCode == 201) {
       print('SUCCESS WITH PAYLOAD ${i + 1}!');
       break;
    }
  }
}
