import os

filepath = 'C:/Users/Lenovo/.gemini/antigravity-ide/brain/b6c8a237-b1a3-4608-8922-b466f6ab8e7e/task.md'
if os.path.exists(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    content = content.replace("- [ ] Migrate & Redesign Discover / Get Support / Search / Categories", "- [x] Migrate & Redesign Discover / Get Support / Search / Categories")
    content = content.replace("- [ ] Migrate & Redesign Wellness Zone", "- [x] Migrate & Redesign Wellness Zone")
    content = content.replace("- [ ] Migrate & Redesign Daily Mood", "- [x] Migrate & Redesign Daily Mood")
    content = content.replace("- [ ] Implement Emergency Support", "- [x] Implement Emergency Support")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
print("Updated task.md")
