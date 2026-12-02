import os
import re

def replace_in_file(filepath, pattern, replacement):
    if not os.path.exists(filepath):
        return
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    new_content = re.sub(pattern, replacement, content)
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(new_content)

# 1. Fix auth screens pointing to old patient_shell
auth_files = [
    'lib/screens/auth/patient_register_screen.dart',
    'lib/screens/auth/splash_screen.dart',
    'lib/screens/auth/universal_login_screen.dart',
    'lib/screens/auth/workspace_selector_screen.dart'
]
for f in auth_files:
    replace_in_file(f, r"import '\.\./patient/patient_shell\.dart';", "import '../../core/router/patient_shell.dart';")

# 2. Fix ProviderShell
provider_shell = 'lib/screens/provider/provider_shell.dart'
if os.path.exists(provider_shell):
    with open(provider_shell, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # We might have missed some in the previous regex. Let's just do standard string replacements.
    content = content.replace("case 'psychiatrist':\n        return const PsychiatristHome();", "case 'psychiatrist':\n        return const ExpertDashboardScreen();")
    content = content.replace("case 'counselor':\n        return const CounselorHome();", "case 'counselor':\n        return const ExpertDashboardScreen();")
    content = content.replace("case 'business_coach':\n        return const BusinessCoachHome();", "case 'business_coach':\n        return const ExpertDashboardScreen();")
    content = content.replace("case 'buddy':\n        return const BuddyHome();", "case 'buddy':\n        return const ExpertDashboardScreen();")
    content = content.replace("default:\n        return const PsychiatristHome();", "default:\n        return const ExpertDashboardScreen();")
    
    content = content.replace("case 'psychiatrist': return const PsychiatristHome();", "case 'psychiatrist': return const ExpertDashboardScreen();")
    content = content.replace("case 'counselor': return const CounselorHome();", "case 'counselor': return const ExpertDashboardScreen();")
    content = content.replace("case 'business_coach': return const BusinessCoachHome();", "case 'business_coach': return const ExpertDashboardScreen();")
    content = content.replace("case 'buddy': return const BuddyHome();", "case 'buddy': return const ExpertDashboardScreen();")
    content = content.replace("default: return const PsychiatristHome();", "default: return const ExpertDashboardScreen();")
    
    # And check for one-liners
    content = re.sub(r"PsychiatristHome\(\)", "ExpertDashboardScreen()", content)
    content = re.sub(r"CounselorHome\(\)", "ExpertDashboardScreen()", content)
    content = re.sub(r"BusinessCoachHome\(\)", "ExpertDashboardScreen()", content)
    content = re.sub(r"BuddyHome\(\)", "ExpertDashboardScreen()", content)
    content = re.sub(r"ProviderScheduleScreen\(\)", "Center(child: Text('Schedule removed'))", content)
    
    with open(provider_shell, 'w', encoding='utf-8') as f:
        f.write(content)

# 3. Fix app_header
app_header = 'lib/widgets/app_header.dart'
replace_in_file(app_header, r"import '\.\./screens/patient/wallet_screen_v2\.dart';", "import '../features/wallet/presentation/pages/wallet_screen.dart';")
replace_in_file(app_header, r"WalletScreenV2", "WalletScreen")

# 4. Fix index.dart
index = 'lib/widgets/index.dart'
replace_in_file(index, r"export 'sidebar_navigation\.dart';\n", "")

print("Fixed remaining errors.")
