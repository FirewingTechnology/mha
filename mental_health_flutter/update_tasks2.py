import os

filepath = 'C:/Users/Lenovo/.gemini/antigravity-ide/brain/b6c8a237-b1a3-4608-8922-b466f6ab8e7e/task.md'
if os.path.exists(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    content = content.replace("- [ ] Delete obsolete appointment-booking screens from lib/screens/patient/", "- [x] Delete obsolete appointment-booking screens from lib/screens/patient/")
    content = content.replace("- [ ] Delete obsolete appointment-booking screens from lib/screens/provider/", "- [x] Delete obsolete appointment-booking screens from lib/screens/provider/")
    content = content.replace("- [ ] Scaffold missing DDD directories", "- [x] Scaffold missing DDD directories")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
print("Updated task.md")
