import os

def fix_profile_controller():
    filepath = 'lib/features/profile/presentation/controllers/profile_controller.dart'
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        content = content.replace("repo.getProfile(user.id, user.role)", "repo.getProfile(user.id ?? '', user.role)")
        content = content.replace("repo.updateProfile(user.id, user.role, updates)", "repo.updateProfile(user.id ?? '', user.role, updates)")
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)

def fix_wallet_controller():
    filepath = 'lib/features/wallet/presentation/controllers/wallet_controller.dart'
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        content = content.replace("repo.getBalance(user.id)", "repo.getBalance(user.id ?? '')")
        content = content.replace("repo.getTransactions(user.id)", "repo.getTransactions(user.id ?? '')")
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)

def fix_profile_screen():
    filepath = 'lib/features/profile/presentation/pages/profile_screen.dart'
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        content = content.replace("user.profileImage", "user.profilePicture")
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)

fix_profile_controller()
fix_wallet_controller()
fix_profile_screen()
print("Fixed remaining controller type errors.")
