import os

filepath = 'lib/screens/auth/patient_register_screen.dart'
if os.path.exists(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # 1. Update imports
    content = content.replace("import 'package:provider/provider.dart';", "import 'package:flutter_riverpod/flutter_riverpod.dart';\nimport '../../features/auth/presentation/controllers/auth_controller.dart';")
    content = content.replace("import '../../providers/auth_provider.dart';", "")
    
    # 2. Update StatefulWidget to ConsumerStatefulWidget
    content = content.replace("class PatientRegisterScreen extends StatefulWidget {", "class PatientRegisterScreen extends ConsumerStatefulWidget {")
    content = content.replace("State<PatientRegisterScreen> createState() => _PatientRegisterScreenState();", "ConsumerState<PatientRegisterScreen> createState() => _PatientRegisterScreenState();")
    content = content.replace("class _PatientRegisterScreenState extends State<PatientRegisterScreen> {", "class _PatientRegisterScreenState extends ConsumerState<PatientRegisterScreen> {")
    
    # 3. Update register logic
    old_register = """    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.register(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      fullName: _fullNameCtrl.text.trim(),
      role: 'user',
      phoneNumber: _phoneCtrl.text.trim().isNotEmpty
          ? _phoneCtrl.text.trim()
          : null,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PatientShell()),
        (route) => false,
      );
    } else {
      _showError(auth.errorMessage ?? 'Registration failed. Please try again.');
    }"""
    
    new_register = """    final success = await ref.read(authControllerProvider.notifier).register(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      fullName: _fullNameCtrl.text.trim(),
      role: 'user',
      phoneNumber: _phoneCtrl.text.trim().isNotEmpty ? _phoneCtrl.text.trim() : null,
    );
    
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.shell, (route) => false);
    } else {
      _showError(ref.read(authControllerProvider).errorMessage ?? 'Registration failed. Please try again.');
    }"""
    content = content.replace(old_register, new_register)
    
    # 4. Also there is a back-to-login button. Let's make sure it routes properly to AppRouter.login
    # It might use Navigator.pushReplacement
    content = content.replace("Navigator.pushReplacement(\n                          context,\n                          MaterialPageRoute(\n                              builder: (_) => const UniversalLoginScreen()),\n                        )", "Navigator.pushReplacementNamed(context, AppRouter.login)")
    content = content.replace("import '../../core/router/patient_shell.dart';", "import '../../core/router/app_router.dart';")
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
print("Updated patient_register_screen.dart")
