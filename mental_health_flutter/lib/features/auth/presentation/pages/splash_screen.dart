import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/nivara_ui.dart';
import '../../../../core/widgets/nivara_motion.dart';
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
    String statusText = 'Preparing your calm space...';

    switch (launchState) {
      case LaunchState.networkCheck:
        statusText = 'Checking connectivity...';
        break;
      case LaunchState.networkError:
        statusText = 'No internet connection';
        break;
      case LaunchState.versionCheck:
        statusText = 'Checking app version...';
        break;
      case LaunchState.authCheck:
        statusText = 'Verifying session...';
        break;
      case LaunchState.preloading:
        statusText = 'Loading your profile...';
        break;
      default:
        break;
    }

    return Scaffold(
      body: NivaraTexturedBackground(
        textureAsset: 'assets/images/wellness/bg_botanical_texture.jpg',
        textureOpacity: 0.11,
        showOrbs: false,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const NivaraBreathing3DOrb(size: 118),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                    decoration: BoxDecoration(
                      color: NivaraColors.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(NivaraRadii.xl),
                      border: Border.all(color: NivaraColors.border),
                      boxShadow: NivaraShadows.elevated,
                    ),
                    child: const NivaraBrandLogo(height: 54),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Feel Heard. Connect. Heal.',
                    textAlign: TextAlign.center,
                    style: NivaraTypography.h2(color: NivaraColors.primaryDark),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Confidential mental wellness & specialist care',
                    textAlign: TextAlign.center,
                    style: NivaraTypography.bodySmall(),
                  ),
                  const SizedBox(height: 40),
                  if (launchState == LaunchState.networkError)
                    _buildNetworkError(context)
                  else
                    Column(
                      children: [
                        const SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            color: NivaraColors.primary,
                            strokeWidth: 2.6,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(statusText, style: NivaraTypography.caption()),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNetworkError(BuildContext context) {
    return NivaraCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(Icons.wifi_off_rounded, color: NivaraColors.error, size: 36),
          const SizedBox(height: 10),
          Text('No Internet Connection', style: NivaraTypography.h3()),
          const SizedBox(height: 6),
          Text(
            'Please check your network and try again.',
            textAlign: TextAlign.center,
            style: NivaraTypography.bodySmall(),
          ),
          const SizedBox(height: 16),
          NivaraPrimaryButton(
            label: 'Retry',
            onPressed: () {
              ref.read(launchControllerProvider.notifier).startLaunchSequence();
            },
          ),
        ],
      ),
    );
  }
}
