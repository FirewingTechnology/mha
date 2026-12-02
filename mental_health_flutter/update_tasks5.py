import os

filepath = 'C:/Users/Lenovo/.gemini/antigravity-ide/brain/b6c8a237-b1a3-4608-8922-b466f6ab8e7e/task.md'
if os.path.exists(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    content = content.replace("- [ ] Install/verify dependencies", "- [x] Install/verify dependencies")
    content = content.replace("- [ ] Create LaunchController", "- [x] Create LaunchController")
    content = content.replace("- [ ] Update SplashScreen", "- [x] Update SplashScreen")
    content = content.replace("- [ ] Update WorkspaceSelectorScreen", "- [x] Update WorkspaceSelectorScreen")
    content = content.replace("- [ ] Create OnboardingScreen", "- [x] Create OnboardingScreen")
    content = content.replace("- [ ] Create WelcomeScreen", "- [x] Create WelcomeScreen")
    content = content.replace("- [ ] Update AppRouter", "- [x] Update AppRouter")
    content = content.replace("- [ ] Integrate Wallet, Profile, and Notification prefetching", "- [x] Integrate Wallet, Profile, and Notification prefetching")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
print("Updated task.md")
