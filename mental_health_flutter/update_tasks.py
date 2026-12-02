import os

filepath = 'C:/Users/Lenovo/.gemini/antigravity-ide/brain/b6c8a237-b1a3-4608-8922-b466f6ab8e7e/task.md'
if os.path.exists(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    content = content.replace("- [/] Fix 125 remaining analyzer issues", "- [x] Fix 125 remaining analyzer issues")
    content = content.replace("- [ ] Final Verification: Run lutter build apk --debug to confirm compilation", "- [x] Final Verification: Run lutter build apk --debug to confirm compilation")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
print("Updated task.md")
