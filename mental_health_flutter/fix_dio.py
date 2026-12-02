import os
import re

for root, dirs, files in os.walk('lib/features'):
    for file in files:
        if file.endswith('_repository_impl.dart'):
            filepath = os.path.join(root, file)
            with open(filepath, 'r', encoding='utf-8') as f:
                content = f.read()
            
            orig_content = content
            
            # Find the provider block
            # e.g.:
            # final xyzRepositoryProvider = Provider<XyzRepositoryImpl>((ref) {
            #   final dio = ref.watch(apiClientProvider);
            #   return XyzRepositoryImpl(dio);
            # });
            #
            # Change dio in the constructor to dio.dio or change the variable name.
            
            # simplest approach:
            content = re.sub(r'final dio = ref\.watch\(apiClientProvider\);', r'final apiService = ref.watch(apiClientProvider);', content)
            content = re.sub(r'return (\w+RepositoryImpl)\(dio\);', r'return \1(apiService.dio);', content)

            if content != orig_content:
                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write(content)

print("Fixed dio injection.")
