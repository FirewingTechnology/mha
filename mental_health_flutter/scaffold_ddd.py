import os

features = [
    'wellness',
    'daily_mood',
    'emergency',
    'rewards',
    'referrals',
    'expert_dashboard'
]

subdirs = [
    'data/models',
    'data/repositories',
    'presentation/controllers',
    'presentation/pages',
    'presentation/widgets'
]

for feature in features:
    for subdir in subdirs:
        path = os.path.join('lib', 'features', feature, subdir)
        os.makedirs(path, exist_ok=True)
        # Add a .gitkeep so the directory is tracked if empty
        with open(os.path.join(path, '.gitkeep'), 'w') as f:
            f.write('')

print("Scaffolded new DDD directories.")
