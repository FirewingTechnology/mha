import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/controllers/launch_controller.dart';
import '../../../../screens/provider/provider_shell.dart';
import '../controllers/auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(launchControllerProvider.notifier).startLaunchSequence();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<LaunchState>(launchControllerProvider, (previous, next) {
      if (next == LaunchState.routingWorkspace) {
        Navigator.of(context).pushReplacementNamed(AppRouter.workspace);
      } else if (next == LaunchState.routingOnboarding) {
        Navigator.of(context).pushReplacementNamed(AppRouter.onboarding);
      } else if (next == LaunchState.routingWelcome) {
        Navigator.of(context).pushReplacementNamed(AppRouter.welcome);
      } else if (next == LaunchState.completed) {
        final role = ref.read(authControllerProvider).user?.role.toLowerCase() ?? 'patient';
        if (role == 'patient' || role == 'user') {
          Navigator.of(context).pushReplacementNamed(AppRouter.shell);
        } else if (role == 'admin' || role == 'super_admin' || role == 'founder') {
          Navigator.of(context).pushReplacementNamed(AppRouter.admin);
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => ProviderShell(role: role)),
          );
        }
      }
    });

    final launchState = ref.watch(launchControllerProvider);
    String statusText = 'Initializing...';
    
    switch (launchState) {
      case LaunchState.networkCheck:
        statusText = 'Checking connectivity...';
        break;
      case LaunchState.networkError:
        statusText = 'No internet connection';
        break;
      case LaunchState.versionCheck:
        statusText = 'Checking version...';
        break;
      case LaunchState.authCheck:
        statusText = 'Authenticating...';
        break;
      case LaunchState.preloading:
        statusText = 'Loading your profile...';
        break;
      default:
        break;
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryColor,
              const Color(0xFFC04C1F), // Darker primary
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/nivara_logo.png',
                width: 320,
                height: 320,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.favorite_rounded,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                'Feel Better. Connect. Heal.',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.9),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 48),
              if (launchState == LaunchState.networkError)
                _buildNetworkError(context)
              else
                Column(
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        color: Colors.white.withValues(alpha: 0.9),
                        strokeWidth: 2.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      statusText,
                      style: GoogleFonts.inter(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNetworkError(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.wifi_off, color: Colors.white, size: 40),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            ref.read(launchControllerProvider.notifier).startLaunchSequence();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.primaryColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text('Retry'),
        ),
      ],
    );
  }
}
