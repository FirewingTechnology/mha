import os

filepath = 'lib/features/home/presentation/pages/home_screen.dart'
with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("expert.firstName", "expert.fullName.split(' ').first")

with open(filepath, 'w', encoding='utf-8') as f:
    f.write(content)
print("Fixed firstName in home_screen.dart")
