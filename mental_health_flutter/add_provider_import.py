import os

files_with_provider = [
    'lib/screens/auth/patient_register_screen.dart',
    'lib/screens/auth/professional_register_screen.dart',
    'lib/screens/auth/splash_screen.dart',
    'lib/screens/auth/universal_login_screen.dart',
    'lib/screens/auth/workspace_selector_screen.dart',
    'lib/screens/patient/appointments_screen.dart',
    'lib/screens/patient/chat_list_screen.dart',
    'lib/screens/patient/chat_with_doctor_screen.dart',
    'lib/screens/patient/doctor_profile_screen.dart',
    'lib/screens/patient/doctor_rating_screen.dart',
    'lib/screens/patient/profile_edit_screen.dart',
    'lib/screens/patient/progress_chart_screen.dart',
    'lib/screens/patient/psychiatrist_profile_screen.dart',
    'lib/screens/patient/psychiatrist_rating_screen.dart',
    'lib/screens/patient/user_dashboard_v2.dart',
    'lib/screens/patient/wallet_screen_v2.dart',
    'lib/screens/provider/buddy_home.dart',
    'lib/screens/provider/business_coach_home.dart',
    'lib/screens/provider/counselor_home.dart',
    'lib/screens/provider/psychiatrist_home.dart',
    'lib/widgets/live_session_wallet_tracker.dart'
]

for filepath in files_with_provider:
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        if "import 'package:provider/provider.dart';" not in content:
            idx = content.find('import ')
            if idx != -1:
                end_idx = content.find(';', idx)
                content = content[:end_idx+1] + "\nimport 'package:provider/provider.dart';" + content[end_idx+1:]
                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write(content)

print("Added provider import to old screens.")
