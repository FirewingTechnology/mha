import os

filepath = 'lib/features/auth/presentation/pages/welcome_screen.dart'
if os.path.exists(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    content = content.replace("onPressed: () => Navigator.of(context).pushReplacementNamed(AppRouter.login),\n                  style: OutlinedButton.styleFrom", "onPressed: () => Navigator.of(context).pushReplacementNamed(AppRouter.register),\n                  style: OutlinedButton.styleFrom")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
print("Updated welcome_screen.dart")
