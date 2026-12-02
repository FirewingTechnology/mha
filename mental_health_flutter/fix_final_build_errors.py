import os

def fix_home():
    filepath = 'lib/features/home/presentation/pages/home_screen.dart'
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        content = content.replace("e.firstName", "e.fullName.split(' ')[0]")
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)

def fix_profile():
    filepath = 'lib/features/profile/presentation/pages/profile_screen.dart'
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        content = content.replace("user?.profileImage", "user?.profilePicture")
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)

fix_home()
fix_profile()
print("Fixed remaining build errors.")
