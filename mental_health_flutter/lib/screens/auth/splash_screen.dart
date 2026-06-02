import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/theme_config.dart';
import '../../widgets/app_logo.dart';
import '../patient/patient_shell.dart';
import '../provider/provider_shell.dart';
import 'portal_selection_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Defer auth check to after first frame to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuth();
    });
  }

  Future<void> _checkAuth() async {
    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.init();

    if (!mounted) return;
    
    // Wait for 2 seconds minimum for splash screen
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    if (authProvider.isLoggedIn && authProvider.currentUser != null) {
      final role = authProvider.currentUser!.role;
      
      // Navigate to appropriate dashboard based on role
      Widget dashboard;
      switch (role.toLowerCase()) {
        case 'patient':
        case 'user':
          dashboard = const PatientShell();
          break;
        case 'psychiatrist':
        case 'doctor':
        case 'counselor':
        case 'mentor':
        case 'business_coach':
        case 'buddy':
          dashboard = ProviderShell(role: role.toLowerCase());
          break;
        default:
          dashboard = const PortalSelectionScreen();
      }
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => dashboard),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const PortalSelectionScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              ThemeConfig.primaryColor,
              ThemeConfig.primaryColor.withValues(alpha: 0.9),
              ThemeConfig.primaryColor.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo
              SizedBox(
                width: 160,
                height: 160,
                child: Image.asset(
                  'assets/images/Inouraa_logo_black.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.favorite,
                      size: 120,
                      color: Colors.white,
                    );
                  },
                ),
              ),
              const SizedBox(height: 48),
              // Tagline
              Text(
                'Mental Health Care Platform',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.8),
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 48),
              // Loading indicator
              CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.8),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
