import os

filepath = 'lib/features/home/presentation/pages/home_screen.dart'
with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace('expert_controller.dart', 'discover_controller.dart')
content = content.replace('expertControllerProvider', 'discoverControllerProvider')
content = content.replace('ExpertState', 'DiscoverState')

with open(filepath, 'w', encoding='utf-8') as f:
    f.write(content)
print("Fixed home_screen.dart")
