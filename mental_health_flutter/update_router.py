import os

filepath = 'lib/core/router/app_router.dart'
if os.path.exists(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    if 'static const String register = \'/register\';' not in content:
        content = content.replace("static const String login = '/login';", "static const String login = '/login';\n  static const String register = '/register';")
        content = content.replace("import '../../features/auth/presentation/pages/universal_login_screen.dart';", "import '../../features/auth/presentation/pages/universal_login_screen.dart';\nimport '../../screens/auth/patient_register_screen.dart';")
        content = content.replace("case login:\n        return MaterialPageRoute(builder: (_) => const UniversalLoginScreen());", "case login:\n        return MaterialPageRoute(builder: (_) => const UniversalLoginScreen());\n      case register:\n        return MaterialPageRoute(builder: (_) => const PatientRegisterScreen());")
        
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print("Updated app_router.dart")
    else:
        print("Already updated app_router.dart")
