import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../core/theme/nivara_theme.dart';
import '../../core/widgets/global_animated_background.dart';
import '../../core/router/app_router.dart';
import 'universal_login_screen.dart';

// Import our new Premium UI Widgets
import '../../features/auth/presentation/widgets/register/animated_stepper.dart';
import '../../features/auth/presentation/widgets/register/premium_input_field.dart';
import '../../features/auth/presentation/widgets/register/password_strength_indicator.dart';
import '../../features/auth/presentation/widgets/register/secure_info_card.dart';
import '../../features/auth/presentation/widgets/register/healing_button.dart';

class PatientRegisterScreen extends ConsumerStatefulWidget {
  const PatientRegisterScreen({super.key});

  @override
  ConsumerState<PatientRegisterScreen> createState() => _PatientRegisterScreenState();
}

class _PatientRegisterScreenState extends ConsumerState<PatientRegisterScreen> {
  int _step = 0; // 0 = Account, 1 = Personal Info
  bool _isLoading = false;

  // Step 1 controllers
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // Step 2 controllers / values
  String? _selectedGender;
  DateTime? _dateOfBirth;
  final _dobCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();

  // Form keys
  final _step0Key = GlobalKey<FormState>();
  final _step1Key = GlobalKey<FormState>();

  static const _genderOptions = ['Male', 'Female', 'Non-binary', 'Prefer not to say'];

  @override
  void initState() {
    super.initState();
    // Rebuild on password change for the strength indicator
    _passwordCtrl.addListener(() {
      setState(() {});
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

  // ── Step navigation ──────────────────────────────────────────────────────
  void _nextStep() {
    if (_step == 0) {
      if (!_step0Key.currentState!.validate()) return;
      if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
        _showError('Passwords do not match');
        return;
      }
      setState(() => _step = 1);
    } else if (_step == 1) {
      _registerPatient();
    }
  }

  void _prevStep() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _registerPatient() async {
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
        content: Text(message, style: GoogleFonts.outfit(fontSize: 14)),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundColor: Colors.white.withOpacity(0.92),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              color: NivaraTheme.textDarkCharcoal,
              onPressed: _step > 0
                  ? _prevStep
                  : () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pushReplacementNamed(context, '/');
                      }
                    },
            ),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Clean Calming Background
          const GlobalAnimatedBackground(),

          // Main Content
          SafeArea(
            child: Column(
              children: [
                _buildHeader().animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),
                const SizedBox(height: 16),
                
                // Animated Stepper
                AnimatedStepper(currentStep: _step, totalSteps: 2),
                
                const SizedBox(height: 24),
                
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: _buildLiquidGlassCard(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.05, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: _step == 0
                            ? _buildStep0(key: const ValueKey('step0'))
                            : _buildStep1(key: const ValueKey('step1')),
                      ),
                    ),
                  ),
                ),
                
                // Bottom Button Layer
                _buildBottomBar().animate().fadeIn(duration: 600.ms, delay: 200.ms).slideY(begin: 0.2, end: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo with gentle breathing animation
        Image.asset('assets/images/nivara_logo.png', height: 60)
            .animate(onPlay: (controller) => controller.repeat(reverse: true))
            .scaleXY(begin: 1.0, end: 1.05, duration: 3000.ms)
            .then(delay: 500.ms),
            
        const SizedBox(height: 16),
        
        // Premium Apple-style Typography
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: GoogleFonts.outfit(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
            children: [
              const TextSpan(text: 'Create '),
              TextSpan(
                text: 'Account',
                style: GoogleFonts.outfit(
                  color: NivaraTheme.healingOrange,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Let's begin your healing journey.",
          style: GoogleFonts.outfit(
            fontSize: 16,
            color: Colors.white.withOpacity(0.9),
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildLiquidGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: NivaraTheme.healingOrange.withOpacity(0.1),
                blurRadius: 30,
                spreadRadius: 5,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: child,
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _buildStep0({Key? key}) {
    return Form(
      key: _step0Key,
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SecureInfoCard().animate().fadeIn(delay: 100.ms).slideX(begin: -0.05),
          const SizedBox(height: 32),
          
          PremiumInputField(
            controller: _fullNameCtrl,
            label: 'Full Name',
            icon: Icons.person_outline_rounded,
            textCapitalization: TextCapitalization.words,
            validator: (v) => (v == null || v.isEmpty) ? 'Full name is required' : null,
          ).animate().fadeIn(delay: 150.ms).slideX(begin: -0.05),
          
          const SizedBox(height: 20),
          
          PremiumInputField(
            controller: _emailCtrl,
            label: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Email is required';
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
                return 'Enter a valid email';
              }
              return null;
            },
          ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.05),
          
          const SizedBox(height: 20),
          
          PremiumInputField(
            controller: _phoneCtrl,
            label: 'Phone Number (optional)',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ).animate().fadeIn(delay: 250.ms).slideX(begin: -0.05),
          
          const SizedBox(height: 20),
          
          PremiumInputField(
            controller: _passwordCtrl,
            label: 'Password',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: NivaraTheme.textSecondary,
                size: 20,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 8) return 'Password must be at least 8 characters';
              return null;
            },
          ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.05),
          
          PasswordStrengthIndicator(password: _passwordCtrl.text),
          
          const SizedBox(height: 20),
          
          PremiumInputField(
            controller: _confirmPasswordCtrl,
            label: 'Confirm Password',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscureConfirm,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: NivaraTheme.textSecondary,
                size: 20,
              ),
              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
            ),
            validator: (v) => (v == null || v.isEmpty) ? 'Please confirm your password' : null,
          ).animate().fadeIn(delay: 350.ms).slideX(begin: -0.05),
          
          const SizedBox(height: 32),
          _buildSignInLink().animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }

  Widget _buildStep1({Key? key}) {
    return Form(
      key: _step1Key,
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About You',
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: NivaraTheme.textDarkCharcoal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This helps us personalize your healing journey.',
            style: GoogleFonts.outfit(fontSize: 15, color: NivaraTheme.textSecondary),
          ),
          const SizedBox(height: 32),
          
          // Reusing PremiumInputField styling for Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.5)),
            ),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedGender,
              dropdownColor: NivaraTheme.warmWhite,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: NivaraTheme.healingOrange),
              decoration: InputDecoration(
                labelText: 'Gender (optional)',
                labelStyle: GoogleFonts.outfit(color: NivaraTheme.textSecondary, fontWeight: FontWeight.w500),
                prefixIcon: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: NivaraTheme.warmWhite,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.wc_rounded, size: 20, color: NivaraTheme.textSecondary),
                ),
                border: InputBorder.none,
              ),
              items: _genderOptions
                  .map((g) => DropdownMenuItem(value: g, child: Text(g, style: GoogleFonts.outfit(color: NivaraTheme.textDarkCharcoal, fontWeight: FontWeight.w500))))
                  .toList(),
              onChanged: (v) => setState(() => _selectedGender = v),
            ),
          ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.05),
          
          const SizedBox(height: 20),
          
          GestureDetector(
            onTap: _pickDateOfBirth,
            child: AbsorbPointer(
              child: PremiumInputField(
                controller: _dobCtrl,
                label: 'Date of Birth (optional)',
                icon: Icons.cake_outlined,
              ),
            ),
          ).animate().fadeIn(delay: 150.ms).slideX(begin: -0.05),
          
          const SizedBox(height: 20),
          
          PremiumInputField(
            controller: _cityCtrl,
            label: 'City / State',
            icon: Icons.location_on_outlined,
          ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.05),
          
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: NivaraTheme.softTeal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: NivaraTheme.softTeal.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: NivaraTheme.softTeal, size: 24),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'You can always skip this step and fill it in later from your profile.',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: NivaraTheme.textDarkCharcoal.withOpacity(0.8),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 250.ms).slideX(begin: -0.05),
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
            primary: NivaraTheme.healingOrange,
            onPrimary: Colors.white,
            surface: NivaraTheme.warmWhite,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dateOfBirth = picked;
        _dobCtrl.text = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
      });
    }
  }

  Widget _buildSignInLink() {
    return Center(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const UniversalLoginScreen()),
          ),
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.outfit(fontSize: 15, color: NivaraTheme.textSecondary),
              children: [
                const TextSpan(text: 'Already have an account? '),
                TextSpan(
                  text: 'Sign In',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w700,
                    color: NivaraTheme.healingOrange,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Row(
        children: [
          if (_step > 0) ...[
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _prevStep,
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  label: Text(
                    'Back',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 3,
            child: HealingButton(
              text: _step == 1 ? 'Complete Registration' : 'Continue',
              isLoading: _isLoading,
              onPressed: _nextStep,
            ),
          ),
        ],
      ),
    );
  }
}
