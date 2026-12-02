import os

filepath = 'lib/features/chat/presentation/pages/chat_rooms_screen.dart'
with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

content = content.replace("const EdgeInsets.top(4)", "const EdgeInsets.only(top: 4)")

with open(filepath, 'w', encoding='utf-8') as f:
    f.write(content)
print("Fixed chat_rooms_screen.dart")
