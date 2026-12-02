import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/features/ai_companion/data/repositories/ai_repository_impl.dart';
import 'package:mental_health_flutter/features/ai_companion/data/models/ai_model.dart';

class AIState {
  final AIModel? data;
  final bool isLoading;
  final String? errorMessage;

  AIState({
    this.data,
    this.isLoading = false,
    this.errorMessage,
  });

  AIState copyWith({
    AIModel? data,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AIState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final aiControllerProvider = StateNotifierProvider<AIController, AIState>((ref) {
  return AIController(ref);
});

class AIController extends StateNotifier<AIState> {
  final Ref _ref;

  AIController(this._ref) : super(AIState());

  Future<void> fetchRecommendation() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(aiRepositoryProvider);
      final data = await repo.getRecommendation();
      state = state.copyWith(isLoading: false, data: data);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> submitIntake(String mood, List<String> triggers) async {
    try {
      final repo = _ref.read(aiRepositoryProvider);
      await repo.submitIntake({'mood': mood, 'triggers': triggers});
      await fetchRecommendation(); // Refresh
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}
