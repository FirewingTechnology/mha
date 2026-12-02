import os

filepath = 'lib/features/auth/presentation/controllers/auth_controller.dart'
with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("import 'package:mental_health_flutter/features/auth/presentation/controllers/auth_controller.dart';", "import 'package:mental_health_flutter/features/auth/data/models/user_model.dart';\nimport 'package:mental_health_flutter/services/api_service.dart';")
content = content.replace("AuthRepositoryImpl(ApiClient().dio)", "AuthRepositoryImpl(ref.watch(apiClientProvider).dio)")

with open(filepath, 'w', encoding='utf-8') as f:
    f.write(content)
print("Fixed auth_controller.dart")
