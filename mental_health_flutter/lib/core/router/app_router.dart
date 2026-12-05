import 'package:flutter/material.dart';

import '../../features/auth/presentation/pages/splash_screen.dart';
import '../../features/auth/presentation/pages/universal_login_screen.dart';
import '../../screens/auth/patient_register_screen.dart';
import '../../screens/auth/professional_register_screen.dart';
import '../../features/auth/presentation/pages/workspace_selector_screen.dart';
import '../../features/auth/presentation/pages/onboarding_screen.dart';
import '../../features/auth/presentation/pages/welcome_screen.dart';
import 'patient_shell.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/admin/presentation/pages/admin_shell.dart';
import '../../screens/patient/video_call_screen.dart';
import '../../screens/patient/audio_call_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String registerProfessional = '/register_professional';
  static const String workspace = '/workspace';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String shell = '/shell';
  static const String home = '/home';
  static const String admin = '/admin';
  static const String videoCall = '/video-call';
  static const String audioCall = '/audio-call';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const UniversalLoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const PatientRegisterScreen());
      case registerProfessional:
        return MaterialPageRoute(builder: (_) => const ProfessionalRegisterScreen());
      case workspace:
        return MaterialPageRoute(builder: (_) => const WorkspaceSelectorScreen());
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());
      case shell:
        return MaterialPageRoute(builder: (_) => const PatientShell());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case admin:
        return MaterialPageRoute(builder: (_) => const AdminShell());
      case videoCall: {
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder: (_) => VideoCallScreen(
            recipientId: args['recipientId']?.toString() ?? '',
            recipientName: args['recipientName']?.toString() ?? 'Professional',
            recipientImage: args['recipientImage']?.toString(),
            appointmentId: args['appointmentId']?.toString(),
          ),
        );
      }
      case audioCall: {
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        return MaterialPageRoute(
          builder: (_) => AudioCallScreen(
            recipientId: args['recipientId']?.toString() ?? '',
            recipientName: args['recipientName']?.toString() ?? 'Professional',
            recipientImage: args['recipientImage']?.toString(),
            appointmentId: args['appointmentId']?.toString(),
          ),
        );
      }
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
