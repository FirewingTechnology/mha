import os

# 1. Update android/settings.gradle.kts
settings_path = r'c:\Users\Lenovo\Downloads\mha\mha\mental_health_flutter\android\settings.gradle.kts'
with open(settings_path, 'r', encoding='utf-8') as f:
    settings_text = f.read()

# Replace repositories block in settings.gradle.kts
if 'jitpack.io' not in settings_text:
    old_repo = '''    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }'''
    new_repo = '''    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
        maven { url = uri("https://jitpack.io") }
    }'''
    settings_text = settings_text.replace(old_repo, new_repo)
    with open(settings_path, 'w', encoding='utf-8') as f:
        f.write(settings_text)

# 2. Update android/build.gradle.kts
build_path = r'c:\Users\Lenovo\Downloads\mha\mha\mental_health_flutter\android\build.gradle.kts'
with open(build_path, 'r', encoding='utf-8') as f:
    build_text = f.read()

if 'jitpack.io' not in build_text:
    old_repo_build = '''allprojects {
    repositories {
        google()
        mavenCentral()
    }
}'''
    new_repo_build = '''allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
}'''
    build_text = build_text.replace(old_repo_build, new_repo_build)
    with open(build_path, 'w', encoding='utf-8') as f:
        f.write(build_text)

# 3. Update android/gradle.properties
gradle_props_path = r'c:\Users\Lenovo\Downloads\mha\mha\mental_health_flutter\android\gradle.properties'
with open(gradle_props_path, 'r', encoding='utf-8') as f:
    gradle_props_text = f.read()

props_to_add = '''
systemProp.http.connectionTimeout=60000
systemProp.http.socketTimeout=60000
systemProp.org.gradle.internal.http.connectionTimeout=60000
systemProp.org.gradle.internal.http.socketTimeout=60000
org.gradle.daemon=true
org.gradle.parallel=true
org.gradle.caching=true
'''
if 'systemProp.http.connectionTimeout' not in gradle_props_text:
    with open(gradle_props_path, 'a', encoding='utf-8') as f:
        f.write(props_to_add)

# 4. Update pubspec.yaml
pubspec_path = r'c:\Users\Lenovo\Downloads\mha\mha\mental_health_flutter\pubspec.yaml'
with open(pubspec_path, 'r', encoding='utf-8') as f:
    pubspec_text = f.read()

pubspec_text = pubspec_text.replace('image_cropper: ^11.0.0', 'image_cropper: ^12.2.1')
pubspec_text = pubspec_text.replace('razorpay_flutter: ^1.4.0', 'razorpay_flutter: ^1.4.5')

with open(pubspec_path, 'w', encoding='utf-8') as f:
    f.write(pubspec_text)
