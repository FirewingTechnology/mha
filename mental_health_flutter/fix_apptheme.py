import os
import re

filepath = 'lib/core/theme/app_theme.dart'
with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

addition = '''  static const Color successColor = Color(0xFF2A9D8F);
  static const Color backgroundDark = Color(0xFF1E1E2C);
  static final List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];'''

content = content.replace('  static const Color successColor = Color(0xFF2A9D8F);', addition)

with open(filepath, 'w', encoding='utf-8') as f:
    f.write(content)
print("Added backgroundDark and cardShadow to AppTheme")
