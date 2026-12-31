import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import '../../../../core/storage/secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/socket/socket_manager.dart';
import 'package:mental_health_flutter/features/auth/data/models/user_model.dart';
import 'package:mental_health_flutter/services/api_service.dart';
import 'package:dio/dio.dart';

import '../../../../core/errors/error_handler.dart';
import '../../../wallet/presentation/controllers/wallet_controller.dart';

final authRepositoryProvider = Provider((ref) => AuthRepositoryImpl(ref.watch(apiClientProvider).dio));

class AuthState {
  final bool isAuthenticated;
  final User? user;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.isAuthenticated = false,
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    User? user,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final Ref ref;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final SecureStorage _storage = SecureStorage();

  AuthController(this.ref) : super(const AuthState()) {
    _checkAuthStatus();
  }

  String _extractErrorMessage(Object e) {
    return ErrorHandler.getUserFriendlyMessage(e);
  }

  Future<void> _checkAuthStatus() async {
    final token = await _storage.getAccessToken();
    if (token != null) {
      await fetchProfile();
    }
  }

  Future<void> _handleTokenData(Map<String, dynamic> tokenData) async {
    final data = tokenData['data'] ?? tokenData;
    final String accessToken = data['accessToken'] ?? data['access_token'];
    final String refreshToken = data['refreshToken'] ?? data['refresh_token'];
    
    await _storage.saveAccessToken(accessToken);
    await _storage.saveRefreshToken(refreshToken);
    
    await fetchProfile();
    
    if (state.user != null) {
      state = state.copyWith(isAuthenticated: true, isLoading: false, clearError: true);
      // Synchronously trigger wallet and discovery preloads
      try {
        await ref.read(walletControllerProvider.notifier).fetchAll();
      } catch (_) {}
    } else {
      throw Exception('Failed to fetch user profile after login');
    }
  }

  Future<bool> login(String username, String password, String role) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final tokenData = await repo.login(username, password, role);
      await _handleTokenData(tokenData);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractErrorMessage(e));
      return false;
    }
  }

  Future<bool> requestMobileOtp(String phoneNumber, String role) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.sendMobileOtp(phoneNumber, role);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractErrorMessage(e));
      return false;
    }
  }

  Future<bool> verifyMobileOtp(String phoneNumber, String otp, String role) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final tokenData = await repo.verifyMobileOtp(phoneNumber, otp, role);
      await _handleTokenData(tokenData);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractErrorMessage(e));
      return false;
    }
  }
  
  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        state = state.copyWith(isLoading: false, errorMessage: 'Google Sign In Cancelled');
        return false;
      }
      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null) {
        state = state.copyWith(isLoading: false, errorMessage: 'Failed to get ID token');
        return false;
      }

      final repo = ref.read(authRepositoryProvider);
      final tokenData = await repo.googleLogin(idToken, 'user');
      await _handleTokenData(tokenData);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractErrorMessage(e));
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phoneNumber,
    String? gender,
    String? dob,
    String? city,
    String? specialization,
    String? experienceYears,
    String? licenseNumber,
    String? shortBio,
    String? profilePhotoPath,
    String? governmentIdPath,
    String? certificatePath,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(authRepositoryProvider);
      final tokenData = await repo.register(
        email: email,
        password: password,
        fullName: fullName,
        role: role,
        phoneNumber: phoneNumber,
        gender: gender,
        dob: dob,
        city: city,
        specialization: specialization,
        experienceYears: experienceYears,
        licenseNumber: licenseNumber,
        shortBio: shortBio,
        profilePhotoPath: profilePhotoPath,
        governmentIdPath: governmentIdPath,
        certificatePath: certificatePath,
      );
      await _handleTokenData(tokenData);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _extractErrorMessage(e));
      return false;
    }
  }

  Future<void> fetchProfile() async {
    try {
      final repo = ref.read(authRepositoryProvider);
      final user = await repo.getProfile();
      state = state.copyWith(user: user, isAuthenticated: true);
      // Connect socket on successful profile fetch
      SocketManager().connect();
    } catch (e) {
      await _storage.clearAll();
      state = const AuthState();
      SocketManager().disconnect();
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken != null) {
        final repo = ref.read(authRepositoryProvider);
        await repo.logout(refreshToken);
      }
    } catch (_) {}
    
    await _storage.clearAll();
    if (await _googleSignIn.isSignedIn()) {
      await _googleSignIn.signOut();
    }
    SocketManager().disconnect();
    state = const AuthState();
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref);
});
