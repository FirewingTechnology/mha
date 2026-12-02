import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../controllers/auth_controller.dart';
import '../../../../screens/provider/provider_shell.dart';

class UniversalLoginScreen extends ConsumerStatefulWidget {
  const UniversalLoginScreen({super.key});

  @override
  ConsumerState<UniversalLoginScreen> createState() => _UniversalLoginScreenState();
}

class _UniversalLoginScreenState extends ConsumerState<UniversalLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isOtpMode = false;
  bool _otpSent = false;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  String _selectedRole = 'user';

  final List<Map<String, String>> _roles = [
    {'value': 'user', 'label': 'Patient / Client'},
    {'value': 'psychiatrist', 'label': 'Psychiatrist'},
    {'value': 'counselor', 'label': 'Counselor / Therapist'},
    {'value': 'mentor', 'label': 'Mentor'},
    {'value': 'business_coach', 'label': 'Business Coach'},
    {'value': 'buddy', 'label': 'Wellness Buddy'},
    {'value': 'admin', 'label': 'Administrator'},
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _otpCtrl.dispose();
    _animCtrl.dispose();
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
        MaterialPageRoute(
          builder: (_) => ProviderShell(role: lowerRole),
        ),
      );
    }
  }

  Future<void> _handleLogin() async {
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
              content: Text('OTP sent to your mobile number!'),
              backgroundColor: AppTheme.successColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          _showError(ref.read(authControllerProvider).errorMessage ?? 'Failed to send OTP.');
        }
        return;
      } else {
        if (_otpCtrl.text.isEmpty) {
          _showError('Please enter the OTP');
          return;
        }
        success = await auth.verifyMobileOtp(_emailCtrl.text.trim(), _otpCtrl.text.trim(), _selectedRole);
      }
    } else {
      success = await auth.login(
        _emailCtrl.text.trim(),
        _passwordCtrl.text,
        _selectedRole,
      );
    }

    if (!mounted) return;

    if (success) {
      _routeAfterLogin(_selectedRole);
    } else {
      _showError(ref.read(authControllerProvider).errorMessage ?? 'Login failed. Please verify credentials.');
    }
  }

  Future<void> _handleGoogleLogin() async {
    final auth = ref.read(authControllerProvider.notifier);
    final success = await auth.signInWithGoogle();
    if (!mounted) return;
    if (success) {
      _routeAfterLogin(_selectedRole);
    } else {
      _showError(ref.read(authControllerProvider).errorMessage ?? 'Google sign-in failed.');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter(fontSize: 13)),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Color(0xFF334155)),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.of(context).pushReplacementNamed(AppRouter.welcome);
            }
          },
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Branding
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Image.asset(
                                'assets/images/nivara_logo.png',
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.spa_rounded,
                                  size: 32,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Welcome Back',
                              style: GoogleFonts.outfit(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sign in to access your consultations & health records',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: const Color(0xFF64748B),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Card Container
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Role Selector Dropdown
                            _buildRoleSelector(),
                            const SizedBox(height: 16),

                            // Email or Phone Field
                            _buildEmailField(),
                            const SizedBox(height: 16),

                            // Password / OTP Field
                            _buildPasswordField(),
                            const SizedBox(height: 12),

                            // Mode Toggle / Forgot Password Row
                            _buildForgotPasswordRow(),
                            const SizedBox(height: 24),

                            // Sign In Button
                            _buildSignInButton(isLoading),
                            const SizedBox(height: 20),

                            // Divider
                            Row(
                              children: [
                                const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    'or continue with',
                                    style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF94A3B8)),
                                  ),
                                ),
                                const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Google Button
                            _buildGoogleButton(isLoading),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Register Options Footer
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B)),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pushNamed(AppRouter.register),
                            child: Text(
                              'Sign Up',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Center(
                        child: TextButton.icon(
                          onPressed: () => Navigator.of(context).pushNamed(AppRouter.registerProfessional),
                          icon: const Icon(Icons.medical_services_outlined, size: 16, color: Color(0xFF0077B6)),
                          label: Text(
                            'Are you a doctor or counselor? Join as Expert',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0077B6),
                            ),
                          ),
                        ),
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

  Widget _buildRoleSelector() {
    return DropdownButtonFormField<String>(
      value: _selectedRole,
      decoration: InputDecoration(
        labelText: 'Account Role',
        labelStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
        prefixIcon: const Icon(Icons.person_outline_rounded, size: 20, color: Color(0xFF64748B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      items: _roles.map((role) {
        return DropdownMenuItem<String>(
          value: role['value'],
          child: Text(
            role['label']!,
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: const Color(0xFF1E293B)),
          ),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) setState(() => _selectedRole = val);
      },
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailCtrl,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: _isOtpMode ? 'Mobile Number' : 'Email Address or Phone',
        hintText: _isOtpMode ? 'e.g. 9876543210' : 'name@example.com',
        labelStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
        prefixIcon: Icon(_isOtpMode ? Icons.phone_android_rounded : Icons.alternate_email_rounded, size: 20, color: const Color(0xFF64748B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) {
          return _isOtpMode ? 'Mobile number is required' : 'Email or phone is required';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    if (_isOtpMode && !_otpSent) return const SizedBox.shrink();

    if (_isOtpMode && _otpSent) {
      return TextFormField(
        controller: _otpCtrl,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => _handleLogin(),
        decoration: InputDecoration(
          labelText: '6-digit OTP',
          labelStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
          prefixIcon: const Icon(Icons.password_rounded, size: 20, color: Color(0xFF64748B)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'OTP is required';
          return null;
        },
      );
    }

    return TextFormField(
      controller: _passwordCtrl,
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _handleLogin(),
      decoration: InputDecoration(
        labelText: 'Password',
        labelStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20, color: Color(0xFF64748B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: 20,
            color: const Color(0xFF94A3B8),
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Password is required';
        return null;
      },
    );
  }

  Widget _buildForgotPasswordRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () {
            setState(() {
              _isOtpMode = !_isOtpMode;
              _otpSent = false;
              _otpCtrl.clear();
            });
          },
          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          child: Text(
            _isOtpMode ? 'Use Password instead' : 'Login via Mobile OTP',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        if (!_isOtpMode)
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password reset instructions sent if email exists.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            child: Text(
              'Forgot password?',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSignInButton(bool isLoading) {
    return ElevatedButton(
      onPressed: isLoading ? null : _handleLogin,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      child: isLoading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isOtpMode && !_otpSent ? 'Send Verification OTP' : 'Sign In',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
    );
  }

  Widget _buildGoogleButton(bool isLoading) {
    return OutlinedButton(
      onPressed: isLoading ? null : _handleGoogleLogin,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: const BorderSide(color: Color(0xFFCBD5E1)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.network(
            'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/768px-Google_%22G%22_logo.svg.png',
            height: 18,
            errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata_rounded, size: 22, color: Color(0xFF4285F4)),
          ),
          const SizedBox(width: 10),
          Text(
            'Sign in with Google',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}
