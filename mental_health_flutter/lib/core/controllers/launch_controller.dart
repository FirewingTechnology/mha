import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../storage/secure_storage.dart';

enum LaunchState {
  initial,
  networkCheck,
  networkError,
  versionCheck,
  authCheck,
  preloading,
  routingWorkspace,
  routingOnboarding,
  routingWelcome,
  completed
}

class LaunchController extends StateNotifier<LaunchState> {
  final Ref ref;
  final SecureStorage _storage = SecureStorage();
  
  LaunchController(this.ref) : super(LaunchState.initial);
  
  Future<void> startLaunchSequence() async {
    // 1. Network Check
    state = LaunchState.networkCheck;
    final connectivityResult = await (Connectivity().checkConnectivity());
    if (connectivityResult.contains(ConnectivityResult.none)) {
      state = LaunchState.networkError;
      return; // Halt if no internet
    }
    
    // 2. Version Check (Stubbed for now)
    state = LaunchState.versionCheck;
    await Future.delayed(const Duration(milliseconds: 500)); 
    
    // 3. Auth Check & JWT validation
    state = LaunchState.authCheck;
    final authState = ref.read(authControllerProvider);
    final token = await _storage.getAccessToken();
    
    if (token != null && authState.user != null) {
      // 4. Preloading & Socket Init
      state = LaunchState.preloading;
      try {
        // Mocking preload times for Wallet/Profile/Notifications
        await Future.delayed(const Duration(milliseconds: 1200));
        state = LaunchState.completed;
      } catch (e) {
        state = LaunchState.completed;
      }
    } else {
      // 5. Check first launch flags
      final hasSelectedWorkspace = await _storage.getHasSelectedWorkspace();
      if (!hasSelectedWorkspace) {
        state = LaunchState.routingWorkspace;
        return;
      }
      
      final hasCompletedOnboarding = await _storage.getHasCompletedOnboarding();
      if (!hasCompletedOnboarding) {
        state = LaunchState.routingOnboarding;
        return;
      }
      
      state = LaunchState.routingWelcome;
    }
  }
}

final launchControllerProvider = StateNotifierProvider<LaunchController, LaunchState>((ref) {
  return LaunchController(ref);
});
