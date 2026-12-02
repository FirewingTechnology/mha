import os

filepath = 'lib/features/discover/presentation/pages/discover_screen.dart'
with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("import '../models/expert_model.dart';", "import 'package:mental_health_flutter/features/discover/data/models/expert_model.dart';")

with open(filepath, 'w', encoding='utf-8') as f:
    f.write(content)
print("Fixed discover_screen.dart import")
