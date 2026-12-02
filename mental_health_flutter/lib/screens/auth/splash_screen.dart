import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/nivara_theme.dart';
import '../../core/widgets/global_animated_background.dart';
import '../../providers/auth_provider.dart';
import '../../core/router/patient_shell.dart';
import '../provider/provider_shell.dart';
import '../admin/admin_shell.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuth();
    });
  }

  Future<void> _checkAuth() async {
    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.init();

    if (!mounted) return;

    // Minimum 2.5 second splash to enjoy the animation
    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    if (authProvider.isLoggedIn && authProvider.currentUser != null) {
      final role = authProvider.currentUser!.role.toLowerCase();
      Widget destination = _resolveDestination(role);
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => destination,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => const WelcomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  Widget _resolveDestination(String role) {
    switch (role) {
      case 'patient':
      case 'user':
        return const PatientShell();
      case 'psychiatrist':
      case 'counselor':
      case 'mentor':
      case 'business_coach':
      case 'buddy':
        return ProviderShell(role: role);
      case 'admin':
        return const AdminShell();
      default:
        // Unknown role — send to welcome
        return const WelcomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const GlobalAnimatedBackground(),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.4),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 20,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Image.asset(
                        'assets/images/nivara_logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.spa_rounded,
                          size: 60,
                          color: NivaraTheme.healingOrange,
                        ),
                      ),
                    ),
                  ),
                )
                .animate()
                .scaleXY(begin: 0.8, end: 1.0, curve: Curves.easeOut, duration: 1000.ms)
                .fadeIn(duration: 800.ms),
                
                const SizedBox(height: 48),
                
                Text(
                  'NIVARA',
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: NivaraTheme.textDarkCharcoal,
                    letterSpacing: 2,
                  ),
                )
                .animate()
                .fadeIn(delay: 400.ms, duration: 800.ms)
                .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                
                const SizedBox(height: 8),
                
                Text(
                  'Feel Better. Connect. Heal.',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: NivaraTheme.textSecondary,
                    letterSpacing: 0.5,
                  ),
                )
                .animate()
                .fadeIn(delay: 600.ms, duration: 800.ms)
                .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                
                const SizedBox(height: 64),
                
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: NivaraTheme.healingOrange,
                    strokeWidth: 2,
                  ),
                ).animate().fadeIn(delay: 1000.ms, duration: 800.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
