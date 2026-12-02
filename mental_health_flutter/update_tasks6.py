import os

filepath = 'C:/Users/Lenovo/.gemini/antigravity-ide/brain/b6c8a237-b1a3-4608-8922-b466f6ab8e7e/task.md'
if os.path.exists(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    content = content.replace("- [ ] Run lutter analyze and fix issues.", "- [x] Run lutter analyze and fix issues.")
    content = content.replace("- [ ] Run lutter build apk to verify.", "- [x] Run lutter build apk to verify.")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
print("Updated task.md")
