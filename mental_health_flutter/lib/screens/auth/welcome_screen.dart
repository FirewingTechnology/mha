import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme_config.dart';
import 'universal_login_screen.dart';
import 'patient_register_screen.dart';
import 'professional_register_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _navigateToPatientRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PatientRegisterScreen()),
    );
  }

  void _navigateToProfessionalRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfessionalRegisterScreen()),
    );
  }

  void _navigateToLogin() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const UniversalLoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.height < 680;

    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: isSmall ? 16 : 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: isSmall ? 8 : 16),
                  _buildHeroSection(isSmall),
                  SizedBox(height: isSmall ? 32 : 48),
                  _buildHeadline(context),
                  const SizedBox(height: 8),
                  _buildSubheadline(context),
                  SizedBox(height: isSmall ? 32 : 48),
                  _buildGetSupportButton(),
                  const SizedBox(height: 16),
                  _buildBecomeExpertButton(),
                  const SizedBox(height: 32),
                  _buildSignInLink(context),
                  const SizedBox(height: 24),
                  _buildTrustBadges(context),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(bool isSmall) {
    final iconSize = isSmall ? 80.0 : 110.0;
    return Center(
      child: Container(
        width: iconSize + 40,
        height: iconSize + 40,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              ThemeConfig.primaryColor.withValues(alpha: 0.15),
              ThemeConfig.primaryColor.withValues(alpha: 0.04),
            ],
          ),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Image.asset(
            'assets/images/Inouraa_logo_black.png',
            width: iconSize,
            height: iconSize,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              Icons.favorite_rounded,
              size: iconSize,
              color: ThemeConfig.primaryColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeadline(BuildContext context) {
    return Text(
      'Feel Better.\nConnect. Heal.',
      style: GoogleFonts.poppins(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        color: ThemeConfig.textPrimary,
        height: 1.15,
        letterSpacing: -0.8,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSubheadline(BuildContext context) {
    return Text(
      'India\'s trusted mental wellness platform.',
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: ThemeConfig.textSecondary,
        height: 1.5,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildGetSupportButton() {
    return _AnimatedPressButton(
      onTap: _navigateToPatientRegister,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              ThemeConfig.primaryColor,
              ThemeConfig.primaryDark,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: ThemeConfig.primaryColor.withValues(alpha: 0.38),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
              'Get Support',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBecomeExpertButton() {
    return _AnimatedPressButton(
      onTap: _navigateToProfessionalRegister,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ThemeConfig.primaryColor,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.workspace_premium_rounded,
                color: ThemeConfig.primaryColor, size: 20),
            const SizedBox(width: 10),
            Text(
              'Become an Expert',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ThemeConfig.primaryColor,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignInLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: ThemeConfig.textSecondary,
          ),
        ),
        GestureDetector(
          onTap: _navigateToLogin,
          child: Text(
            'Sign In',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ThemeConfig.primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrustBadges(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _TrustBadge(icon: Icons.verified_user_rounded, label: 'Safe'),
        const SizedBox(width: 24),
        _TrustBadge(icon: Icons.lock_rounded, label: 'Secure'),
        const SizedBox(width: 24),
        _TrustBadge(icon: Icons.privacy_tip_rounded, label: 'Confidential'),
      ],
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TrustBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: ThemeConfig.secondaryColor),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: ThemeConfig.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _AnimatedPressButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _AnimatedPressButton({required this.child, required this.onTap});

  @override
  State<_AnimatedPressButton> createState() => _AnimatedPressButtonState();
}

class _AnimatedPressButtonState extends State<_AnimatedPressButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(scale: _scaleAnim, child: widget.child),
    );
  }
}
