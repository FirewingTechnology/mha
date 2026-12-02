import os

filepath = 'lib/services/api_service.dart'
with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

# Remove the import from the end
content = content.replace("import 'package:flutter_riverpod/flutter_riverpod.dart';", "")

# Add it to the top
content = "import 'package:flutter_riverpod/flutter_riverpod.dart';\n" + content

with open(filepath, 'w', encoding='utf-8') as f:
    f.write(content)
print("Fixed api_service.dart")
