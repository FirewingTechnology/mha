import os
import re

routes = []
for root, _, files in os.walk('c:/Users/Lenovo/Downloads/mha/mha/mental_health_backend/app/services'):
    for file in files:
        if file.endswith('.py'):
            with open(os.path.join(root, file), 'r', encoding='utf-8') as f:
                content = f.read()
                matches = re.findall(r'@router\.(get|post|put|delete|patch)\([\'"]([^\'"]+)[\'"]', content)
                for method, path in matches:
                    routes.append(f'{file}: {method.upper()} {path}')

with open('routes_output.txt', 'w', encoding='utf-8') as f:
    for route in sorted(routes):
        f.write(route + '\n')
