import os
import re

# 1. Delete extra legacy screens
extra_screens = [
    'lib/screens/patient/patient_shell.dart',
    'lib/screens/patient/categories_screen.dart',
    'lib/screens/patient/chat_list_screen.dart',
    'lib/screens/patient/user_dashboard_v2.dart',
    'lib/screens/patient/user_profile_v2.dart',
    'lib/screens/patient/wallet_screen_v2.dart',
    'lib/widgets/sidebar_navigation.dart' # Likely unused since we have bottom navigation now
]

for s in extra_screens:
    if os.path.exists(s):
        os.remove(s)
        print(f"Deleted {s}")

# 2. Fix Provider Shell (lib/screens/provider/provider_shell.dart)
# Replace imports and references to the removed home screens with ExpertDashboardScreen
provider_shell_path = 'lib/screens/provider/provider_shell.dart'
if os.path.exists(provider_shell_path):
    with open(provider_shell_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Remove old imports
    content = re.sub(r"import 'buddy_home\.dart';\n", "", content)
    content = re.sub(r"import 'business_coach_home\.dart';\n", "", content)
    content = re.sub(r"import 'counselor_home\.dart';\n", "", content)
    content = re.sub(r"import 'psychiatrist_home\.dart';\n", "", content)
    content = re.sub(r"import 'provider_schedule_screen\.dart';\n", "", content)
    
    # Add new import
    content = content.replace("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\nimport '../../features/expert_dashboard/presentation/pages/expert_dashboard_screen.dart';")
    
    # Replace references inside _getRoleSpecificHome and bodies
    content = re.sub(r"case 'psychiatrist':\s*return const PsychiatristHome\(\);", "case 'psychiatrist': return const ExpertDashboardScreen();", content)
    content = re.sub(r"case 'counselor':\s*return const CounselorHome\(\);", "case 'counselor': return const ExpertDashboardScreen();", content)
    content = re.sub(r"case 'business_coach':\s*return const BusinessCoachHome\(\);", "case 'business_coach': return const ExpertDashboardScreen();", content)
    content = re.sub(r"case 'buddy':\s*return const BuddyHome\(\);", "case 'buddy': return const ExpertDashboardScreen();", content)
    content = re.sub(r"default:\s*return const PsychiatristHome\(\);", "default: return const ExpertDashboardScreen();", content)
    
    # Replace ProviderScheduleScreen
    content = re.sub(r"const ProviderScheduleScreen\(\)", "const Center(child: Text('Schedule migrated'))", content)
    
    with open(provider_shell_path, 'w', encoding='utf-8') as f:
        f.write(content)
    print("Fixed provider_shell.dart")

# 3. Fix CategoriesScreen missing go_router
cat_path = 'lib/features/discover/presentation/pages/categories_screen.dart'
if os.path.exists(cat_path):
    with open(cat_path, 'r', encoding='utf-8') as f:
        content = f.read()
    content = content.replace("import 'package:go_router/go_router.dart';", "")
    content = content.replace("context.push('/discover');", "Navigator.pushNamed(context, '/discover');")
    with open(cat_path, 'w', encoding='utf-8') as f:
        f.write(content)
    print("Fixed categories_screen.dart")

print("Cleanup script executed.")
