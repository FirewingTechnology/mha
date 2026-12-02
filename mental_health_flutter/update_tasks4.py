import os

filepath = 'C:/Users/Lenovo/.gemini/antigravity-ide/brain/b6c8a237-b1a3-4608-8922-b466f6ab8e7e/task.md'
if os.path.exists(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    content = content.replace("- [ ] Implement Rewards & Referrals", "- [x] Implement Rewards & Referrals")
    content = content.replace("- [ ] Implement Become an Expert (Profile)", "- [x] Implement Become an Expert (Profile)")
    content = content.replace("- [ ] Consolidate Provider Dashboard (Expert Dashboard)", "- [x] Consolidate Provider Dashboard (Expert Dashboard)")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
print("Updated task.md")
