import os

for root, dirs, files in os.walk('lib/features'):
    for file in files:
        if file.endswith('.dart'):
            filepath = os.path.join(root, file)
            with open(filepath, 'r', encoding='utf-8') as f:
                content = f.read()
            if 'apiClientProvider' in content and 'api_service.dart' not in content:
                # Add import after the first import statement
                idx = content.find('import ')
                end_idx = content.find(';', idx)
                imp = "import 'package:mental_health_flutter/services/api_service.dart';"
                content = content[:end_idx+1] + '\n' + imp + content[end_idx+1:]
                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write(content)

print("Added apiClientProvider imports.")
