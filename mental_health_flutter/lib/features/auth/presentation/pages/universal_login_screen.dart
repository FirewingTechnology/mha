import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/nivara_ui.dart';
import '../../../../core/widgets/nivara_motion.dart';
import '../../../../core/router/app_router.dart';
import '../controllers/auth_controller.dart';
import '../../../../screens/provider/provider_shell.dart';

class UniversalLoginScreen extends ConsumerStatefulWidget {
  const UniversalLoginScreen({super.key});

  @override
  ConsumerState<UniversalLoginScreen> createState() => _UniversalLoginScreenState();
}

class _UniversalLoginScreenState extends ConsumerState<UniversalLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _isOtpMode = false;
  bool _otpSent = false;

  String _selectedRole = 'user';

  final List<Map<String, String>> _roles = const [
    {'value': 'user', 'label': 'Patient / Client'},
    {'value': 'psychiatrist', 'label': 'Psychiatrist'},
    {'value': 'counselor', 'label': 'Counselor / Therapist'},
    {'value': 'mentor', 'label': 'Mentor'},
    {'value': 'business_coach', 'label': 'Business Coach'},
    {'value': 'buddy', 'label': 'Wellness Buddy'},
    {'value': 'admin', 'label': 'Administrator'},
  ];

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _routeAfterLogin(String role) {
    final lowerRole = role.toLowerCase();
    if (lowerRole == 'patient' || lowerRole == 'user') {
      Navigator.of(context).pushReplacementNamed(AppRouter.shell);
    } else if (lowerRole == 'admin') {
      Navigator.of(context).pushReplacementNamed(AppRouter.admin);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ProviderShell(role: lowerRole)),
      );
    }
  }

  Future<void> _handleLogin() async {
    if (ref.read(authControllerProvider).isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    final auth = ref.read(authControllerProvider.notifier);
    bool success = false;

    if (_isOtpMode) {
      if (!_otpSent) {
        success = await auth.requestMobileOtp(_emailCtrl.text.trim(), _selectedRole);
        if (!mounted) return;
        if (success) {
          setState(() => _otpSent = true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('OTP sent to your mobile number'),
              backgroundColor: NivaraColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          _showError(ref.read(authControllerProvider).errorMessage ?? 'Failed to send OTP.');
        }
        return;
      } else {
        if (_otpCtrl.text.trim().isEmpty) {
          _showError('Please enter the OTP');
          return;
        }
        success = await auth.verifyMobileOtp(_emailCtrl.text.trim(), _otpCtrl.text.trim(), _selectedRole);
      }
    } else {
      success = await auth.login(_emailCtrl.text.trim(), _passwordCtrl.text, _selectedRole);
    }

    if (!mounted) return;
    if (success) {
      _routeAfterLogin(_selectedRole);
    } else {
      _showError(ref.read(authControllerProvider).errorMessage ?? 'Login failed. Please verify credentials.');
    }
  }

  Future<void> _handleGoogleLogin() async {
    if (ref.read(authControllerProvider).isLoading) return;
    final auth = ref.read(authControllerProvider.notifier);
    final success = await auth.signInWithGoogle();
    if (!mounted) return;
    if (success) {
      _routeAfterLogin(_selectedRole);
    } else {
      _showError(ref.read(authControllerProvider).errorMessage ?? 'Google sign-in failed.');
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetCtrl = TextEditingController(text: _emailCtrl.text.trim());
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NivaraColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(NivaraRadii.lg)),
        title: Text('Reset Password', style: NivaraTypography.h2()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your registered email address and we will send reset instructions.',
              style: NivaraTypography.bodySmall(),
            ),
            const SizedBox(height: 14),
            NivaraTextField(
              controller: resetCtrl,
              label: 'Email Address',
              prefixIcon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: NivaraTypography.label(color: NivaraColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final email = resetCtrl.text.trim();
              if (email.isEmpty) return;
              Navigator.pop(ctx);
              try {
                await ref.read(authRepositoryProvider).forgotPassword(email);
              } catch (_) {}
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('If an account exists for that email, reset instructions have been sent.'),
                  backgroundColor: NivaraColors.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Send Link'),
          ),
        ],
      ),
    );
    resetCtrl.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: NivaraTypography.bodySmall(color: Colors.white)),
        backgroundColor: NivaraColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(NivaraRadii.md)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: NivaraColors.background,
      body: NivaraTexturedBackground(
        textureAsset: 'assets/images/wellness/bg_soft_waves.jpg',
        textureOpacity: 0.12,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Compact top navigation + brand
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              } else {
                                Navigator.of(context).pushReplacementNamed(AppRouter.welcome);
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: NivaraColors.border),
                              ),
                              child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: NivaraColors.textPrimary),
                            ),
                          ),
                          const Spacer(),
                          const NivaraBrandLogo(height: 28),
                          const Spacer(),
                          const SizedBox(width: 34),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Compact vibrant welcome banner
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [NivaraColors.primaryDark, NivaraColors.primary, Color(0xFF218C85)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(NivaraRadii.lg),
                          boxShadow: NivaraShadows.elevated,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome Back',
                                    style: NivaraTypography.h2(color: Colors.white),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Your calm, private wellness space',
                                    style: NivaraTypography.caption(color: Colors.white.withValues(alpha: 0.88)),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.spa_rounded, color: Colors.white, size: 22),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Compact glass form card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(NivaraRadii.xl),
                          border: Border.all(color: NivaraColors.border),
                          boxShadow: NivaraShadows.card,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Segmented Password vs Mobile OTP toggle
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: NivaraColors.secondarySoft,
                                borderRadius: BorderRadius.circular(NivaraRadii.md),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() {
                                        _isOtpMode = false;
                                        _otpSent = false;
                                        _otpCtrl.clear();
                                      }),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        decoration: BoxDecoration(
                                          color: !_isOtpMode ? NivaraColors.primary : Colors.transparent,
                                          borderRadius: BorderRadius.circular(NivaraRadii.sm),
                                        ),
                                        child: Text(
                                          'Password',
                                          textAlign: TextAlign.center,
                                          style: NivaraTypography.caption(
                                            color: !_isOtpMode ? Colors.white : NivaraColors.primaryDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => setState(() {
                                        _isOtpMode = true;
                                        _otpSent = false;
                                        _otpCtrl.clear();
                                      }),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 200),
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        decoration: BoxDecoration(
                                          color: _isOtpMode ? NivaraColors.primary : Colors.transparent,
                                          borderRadius: BorderRadius.circular(NivaraRadii.sm),
                                        ),
                                        child: Text(
                                          'Mobile OTP',
                                          textAlign: TextAlign.center,
                                          style: NivaraTypography.caption(
                                            color: _isOtpMode ? Colors.white : NivaraColors.primaryDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedRole,
                              isDense: true,
                              decoration: InputDecoration(
                                labelText: 'Account Role',
                                labelStyle: NivaraTypography.caption(color: NivaraColors.primaryDark),
                                filled: true,
                                fillColor: NivaraColors.background,
                                prefixIcon: const Icon(Icons.badge_outlined, size: 19, color: NivaraColors.primary),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(NivaraRadii.md),
                                  borderSide: const BorderSide(color: NivaraColors.border),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(NivaraRadii.md),
                                  borderSide: const BorderSide(color: NivaraColors.border),
                                ),
                              ),
                              items: _roles.map((role) {
                                return DropdownMenuItem<String>(
                                  value: role['value'],
                                  child: Text(role['label']!, style: NivaraTypography.bodySmall(color: NivaraColors.textPrimary)),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedRole = val);
                              },
                            ),
                            const SizedBox(height: 10),
                            NivaraTextField(
                              controller: _emailCtrl,
                              label: _isOtpMode ? 'Mobile Number' : 'Email or Phone',
                              hint: _isOtpMode ? 'e.g. 9876543210' : 'name@example.com',
                              prefixIcon: _isOtpMode ? Icons.phone_android_rounded : Icons.alternate_email_rounded,
                              keyboardType: _isOtpMode ? TextInputType.phone : TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return _isOtpMode ? 'Mobile number is required' : 'Email or phone is required';
                                }
                                return null;
                              },
                            ),
                            if (!_isOtpMode) ...[
                              const SizedBox(height: 10),
                              NivaraPasswordField(
                                controller: _passwordCtrl,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _handleLogin(),
                                validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _showForgotPasswordDialog,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text('Forgot password?', style: NivaraTypography.caption(color: NivaraColors.primary)),
                                ),
                              ),
                            ] else if (_otpSent) ...[
                              const SizedBox(height: 10),
                              NivaraTextField(
                                controller: _otpCtrl,
                                label: '6-digit OTP',
                                hint: 'Enter verification code',
                                prefixIcon: Icons.password_rounded,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _handleLogin(),
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'OTP is required' : null,
                              ),
                            ],
                            const SizedBox(height: 12),
                            NivaraPrimaryButton(
                              label: _isOtpMode && !_otpSent ? 'Send Verification OTP' : 'Sign In',
                              icon: Icons.arrow_forward_rounded,
                              isLoading: isLoading,
                              onPressed: _handleLogin,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Expanded(child: Divider(color: NivaraColors.border)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Text('or', style: NivaraTypography.caption()),
                                ),
                                const Expanded(child: Divider(color: NivaraColors.border)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 44,
                              child: OutlinedButton(
                                onPressed: isLoading ? null : _handleGoogleLogin,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: NivaraColors.surface,
                                  side: const BorderSide(color: NivaraColors.border, width: 1.3),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(NivaraRadii.md),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset('assets/images/google_logo.png', height: 18),
                                    const SizedBox(width: 10),
                                    Text('Continue with Google', style: NivaraTypography.label()),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("New to NIVARA? ", style: NivaraTypography.bodySmall()),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pushNamed(AppRouter.register),
                            child: Text('Create Account', style: NivaraTypography.label(color: NivaraColors.primary)),
                          ),
                          Text('  •  ', style: NivaraTypography.caption()),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pushNamed(AppRouter.registerProfessional),
                            child: Text('Join as Provider', style: NivaraTypography.label(color: NivaraColors.accent)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
