import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/widgets/nivara_ui.dart';
import '../../core/widgets/nivara_motion.dart';
import '../../core/router/app_router.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/pages/universal_login_screen.dart';
import '../../features/auth/presentation/widgets/register/password_strength_indicator.dart';

class PatientRegisterScreen extends ConsumerStatefulWidget {
  const PatientRegisterScreen({super.key});

  @override
  ConsumerState<PatientRegisterScreen> createState() => _PatientRegisterScreenState();
}

class _PatientRegisterScreenState extends ConsumerState<PatientRegisterScreen> {
  int _step = 0; // 0 = Basics, 1 = Security, 2 = Personalize
  bool _isLoading = false;

  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  String? _selectedGender;
  final _dobCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  final _step0Key = GlobalKey<FormState>();
  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();

  static const _genderOptions = ['Male', 'Female', 'Non-binary', 'Prefer not to say'];

  @override
  void initState() {
    super.initState();
    _passwordCtrl.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _dobCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step == 0) {
      if (!_step0Key.currentState!.validate()) return;
      setState(() => _step = 1);
    } else if (_step == 1) {
      if (!_step1Key.currentState!.validate()) return;
      if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
        _showError('Passwords do not match');
        return;
      }
      setState(() => _step = 2);
    } else if (_step == 2) {
      _registerPatient();
    }
  }

  void _prevStep() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _registerPatient() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final success = await ref.read(authControllerProvider.notifier).register(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
          fullName: _fullNameCtrl.text.trim(),
          role: 'user',
          phoneNumber: _phoneCtrl.text.trim().isNotEmpty ? _phoneCtrl.text.trim() : null,
          gender: _selectedGender,
          dob: _dobCtrl.text.trim().isNotEmpty ? _dobCtrl.text.trim() : null,
          city: _cityCtrl.text.trim().isNotEmpty ? _cityCtrl.text.trim() : null,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.shell, (route) => false);
    } else {
      _showError(ref.read(authControllerProvider).errorMessage ?? 'Registration failed. Please try again.');
    }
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

  static const _stepTitles = [
    'Let\'s get to know you',
    'Protect your privacy',
    'Personalize your space',
  ];

  static const _stepSubtitles = [
    'Quick basics — takes under 20 seconds',
    'Create a strong password for your account',
    'Optional details for better care matches',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NivaraColors.background,
      body: NivaraTexturedBackground(
        textureAsset: 'assets/images/wellness/bg_soft_waves.jpg',
        textureOpacity: 0.12,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Compact top bar
                    Row(
                      children: [
                        InkWell(
                          onTap: _step > 0
                              ? _prevStep
                              : () {
                                  if (Navigator.canPop(context)) {
                                    Navigator.pop(context);
                                  } else {
                                    Navigator.pushReplacementNamed(context, AppRouter.welcome);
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: NivaraColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(NivaraRadii.pill),
                          ),
                          child: Text(
                            'Step ${_step + 1}/3',
                            style: NivaraTypography.caption(color: NivaraColors.primaryDark),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Vibrant compact header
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_stepTitles[_step], style: NivaraTypography.h2(color: Colors.white)),
                          const SizedBox(height: 2),
                          Text(
                            _stepSubtitles[_step],
                            style: NivaraTypography.caption(color: Colors.white.withValues(alpha: 0.88)),
                          ),
                          const SizedBox(height: 10),
                          _buildProgressBar(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Compact glass form card with smooth step transition
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(NivaraRadii.xl),
                        border: Border.all(color: NivaraColors.border),
                        boxShadow: NivaraShadows.card,
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _step == 0
                            ? _buildStep0()
                            : _step == 1
                                ? _buildStep1()
                                : _buildStep2(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildBottomBar(),
                    const SizedBox(height: 12),
                    _buildSignInLink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Row(
      children: List.generate(3, (i) {
        final active = i <= _step;
        return Expanded(
          child: Container(
            height: 5,
            margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
            decoration: BoxDecoration(
              color: active ? NivaraColors.accent : Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(NivaraRadii.pill),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStep0() {
    return Form(
      key: _step0Key,
      child: Column(
        key: const ValueKey('step0'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NivaraTextField(
            controller: _fullNameCtrl,
            label: 'Full Name',
            hint: 'Enter your full name',
            prefixIcon: Icons.person_outline_rounded,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Full name is required' : null,
          ),
          const SizedBox(height: 12),
          NivaraTextField(
            controller: _emailCtrl,
            label: 'Email Address',
            hint: 'name@example.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Email is required';
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          NivaraTextField(
            controller: _phoneCtrl,
            label: 'Phone Number (optional)',
            hint: 'e.g. 9876543210',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _nextStep(),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1() {
    return Form(
      key: _step1Key,
      child: Column(
        key: const ValueKey('step1'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NivaraPasswordField(
            controller: _passwordCtrl,
            label: 'Password',
            hint: 'At least 8 characters',
            textInputAction: TextInputAction.next,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 8) return 'Password must be at least 8 characters';
              return null;
            },
          ),
          const SizedBox(height: 8),
          PasswordStrengthIndicator(password: _passwordCtrl.text),
          const SizedBox(height: 12),
          NivaraPasswordField(
            controller: _confirmPasswordCtrl,
            label: 'Confirm Password',
            hint: 'Re-enter your password',
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _nextStep(),
            validator: (v) => (v == null || v.isEmpty) ? 'Please confirm your password' : null,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: NivaraColors.secondarySoft,
              borderRadius: BorderRadius.circular(NivaraRadii.md),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded, size: 16, color: NivaraColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'End-to-end private & confidential.',
                    style: NivaraTypography.caption(color: NivaraColors.primaryDark),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Form(
      key: _step2Key,
      child: Column(
        key: const ValueKey('step2'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Gender (optional)', style: NivaraTypography.label()),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _genderOptions.map((g) {
              final selected = _selectedGender == g;
              return ChoiceChip(
                label: Text(
                  g,
                  style: NivaraTypography.caption(
                    color: selected ? Colors.white : NivaraColors.textPrimary,
                  ),
                ),
                selected: selected,
                selectedColor: NivaraColors.primary,
                backgroundColor: NivaraColors.background,
                side: BorderSide(color: selected ? NivaraColors.primary : NivaraColors.border),
                onSelected: (val) => setState(() => _selectedGender = val ? g : null),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          NivaraTextField(
            controller: _dobCtrl,
            label: 'Date of Birth (optional)',
            hint: 'DD/MM/YYYY',
            prefixIcon: Icons.cake_outlined,
            readOnly: true,
            onTap: _pickDateOfBirth,
          ),
          const SizedBox(height: 12),
          NivaraTextField(
            controller: _cityCtrl,
            label: 'City / State (optional)',
            hint: 'e.g. Pune, Maharashtra',
            prefixIcon: Icons.location_on_outlined,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
          ),
        ],
      ),
    );
  }

  Future<void> _pickDateOfBirth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18 + 4)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: NivaraColors.primary,
            onPrimary: Colors.white,
            surface: NivaraColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _dobCtrl.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  Widget _buildBottomBar() {
    if (_step == 0) {
      return NivaraPrimaryButton(
        label: 'Continue',
        icon: Icons.arrow_forward_rounded,
        isLoading: _isLoading,
        onPressed: _nextStep,
      );
    }
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: NivaraSecondaryButton(
            label: 'Back',
            onPressed: _isLoading ? null : _prevStep,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: NivaraPrimaryButton(
            label: _step == 1 ? 'Next' : 'Create Account',
            icon: Icons.arrow_forward_rounded,
            isLoading: _isLoading,
            onPressed: _nextStep,
          ),
        ),
      ],
    );
  }

  Widget _buildSignInLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Already have an account? ', style: NivaraTypography.bodySmall()),
        GestureDetector(
          onTap: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const UniversalLoginScreen()),
          ),
          child: Text('Sign In', style: NivaraTypography.label(color: NivaraColors.primary)),
        ),
      ],
    );
  }
}
