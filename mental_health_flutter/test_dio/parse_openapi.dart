import 'dart:convert';
import 'dart:io';

void main() async {
  final file = File('openapi.json');
  final content = await file.readAsString();
  final json = jsonDecode(content);
  
  final paths = json['paths'];
  final startSession = paths['/live_sessions/start'];
  if (startSession != null) {
    final post = startSession['post'];
    print('Description: ${post['summary']}');
    final requestBody = post['requestBody'];
    if (requestBody != null) {
      final content = requestBody['content']['application/json']['schema'];
      final ref = content[r'$ref'];
      if (ref != null) {
        final schemaName = ref.split('/').last;
        print('Schema: $schemaName');
        final schema = json['components']['schemas'][schemaName];
        print('Required: ${schema['required']}');
        print('Properties: ${schema['properties']}');
      } else {
        print('Schema: $content');
      }
    }
  } else {
    print('Endpoint not found');
  }
}
