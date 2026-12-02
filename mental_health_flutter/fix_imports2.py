import os

fixes = {
    'features/ai_companion/data/repositories/chat_repository_impl.dart': 'features/chat/data/repositories/chat_repository_impl.dart',
    'features/ai_companion/data/repositories/discover_repository_impl.dart': 'features/discover/data/repositories/discover_repository_impl.dart',
    'features/ai_companion/data/repositories/notification_repository_impl.dart': 'features/notifications/data/repositories/notification_repository_impl.dart',
    'features/ai_companion/data/repositories/payments_repository_impl.dart': 'features/payments/data/repositories/payments_repository_impl.dart',
    'features/ai_companion/data/repositories/profile_repository_impl.dart': 'features/profile/data/repositories/profile_repository_impl.dart',
    'features/ai_companion/data/repositories/session_repository_impl.dart': 'features/session/data/repositories/session_repository_impl.dart',
    'features/ai_companion/data/repositories/wallet_repository_impl.dart': 'features/wallet/data/repositories/wallet_repository_impl.dart',
    '../../../discover/presentation/controllers/expert_controller.dart': 'package:mental_health_flutter/features/discover/presentation/controllers/expert_controller.dart',
    '../../../../shared/widgets/custom_text_field.dart': 'package:mental_health_flutter/widgets/custom_text_field.dart',
    '../../payments/presentation/controllers/payments_controller.dart': 'package:mental_health_flutter/features/payments/presentation/controllers/payments_controller.dart'
}

for root, dirs, files in os.walk('lib'):
    for file in files:
        if file.endswith('.dart'):
            filepath = os.path.join(root, file)
            with open(filepath, 'r', encoding='utf-8') as f:
                content = f.read()
            
            orig_content = content
            for bad, good in fixes.items():
                content = content.replace(bad, good)
            
            # also inject some common missing imports
            imports_to_add = []
            
            if 'AuthRepositoryImpl' in content and 'auth_repository_impl.dart' not in content:
                imports_to_add.append("import 'package:mental_health_flutter/features/auth/data/repositories/auth_repository_impl.dart';")
            if ('<User>' in content or ' User ' in content or '(User ' in content) and 'user_model.dart' not in content:
                imports_to_add.append("import 'package:mental_health_flutter/models/user_model.dart';") # wait, should it be lib/models or features/auth/data/models? 
                # Let's use the features one
                imports_to_add.append("import 'package:mental_health_flutter/features/auth/data/models/user_model.dart';")
            if 'ExpertState' in content and 'expert_controller.dart' not in content:
                imports_to_add.append("import 'package:mental_health_flutter/features/discover/presentation/controllers/expert_controller.dart';")
            
            # remove duplicates in imports_to_add
            imports_to_add = list(set(imports_to_add))
            
            if imports_to_add:
                idx = content.find('import ')
                if idx != -1:
                    end_idx = content.find(';', idx)
                    content = content[:end_idx+1] + '\n' + '\n'.join(imports_to_add) + content[end_idx+1:]
                else:
                    content = '\n'.join(imports_to_add) + '\n' + content
            
            # remove duplicate imports
            lines = content.split('\n')
            new_lines = []
            seen_imports = set()
            for line in lines:
                if line.startswith('import '):
                    if line in seen_imports:
                        continue
                    seen_imports.add(line)
                new_lines.append(line)
            content = '\n'.join(new_lines)

            if content != orig_content:
                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write(content)

print("Fixed imports 2.")
