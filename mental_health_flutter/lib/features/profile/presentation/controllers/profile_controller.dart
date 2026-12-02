import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mental_health_flutter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:mental_health_flutter/features/profile/data/models/profile_model.dart';

class ProfileState {
  final ProfileModel? profile;
  final bool isLoading;
  final String? errorMessage;
  final bool isSaving;

  ProfileState({
    this.profile,
    this.isLoading = false,
    this.errorMessage,
    this.isSaving = false,
  });

  ProfileState copyWith({
    ProfileModel? profile,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? isSaving,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

final profileControllerProvider = StateNotifierProvider<ProfileController, ProfileState>((ref) {
  return ProfileController(ref);
});

class ProfileController extends StateNotifier<ProfileState> {
  final Ref _ref;

  ProfileController(this._ref) : super(ProfileState()) {
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(profileRepositoryProvider);
      final profile = await repo.getProfile(user);
      state = state.copyWith(isLoading: false, profile: profile);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) return false;

    state = state.copyWith(isSaving: true, clearError: true);
    try {
      final repo = _ref.read(profileRepositoryProvider);
      final updatedProfile = await repo.updateProfile(user, updates);
      state = state.copyWith(isSaving: false, profile: updatedProfile);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.toString());
      return false;
    }
  }
}
