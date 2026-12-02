import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/features/discover/data/repositories/discover_repository_impl.dart';
import '../../../../core/socket/socket_manager.dart';
import 'package:mental_health_flutter/features/discover/data/models/expert_model.dart';

class DiscoverState {
  final List<ExpertModel> experts;
  final bool isLoading;
  final bool hasMore;
  final String? errorMessage;
  
  // Filters
  final String? selectedRole;
  final String? liveStatus;
  final String sortBy;

  DiscoverState({
    this.experts = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.errorMessage,
    this.selectedRole,
    this.liveStatus,
    this.sortBy = 'rating',
  });

  DiscoverState copyWith({
    List<ExpertModel>? experts,
    bool? isLoading,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
    String? selectedRole,
    String? liveStatus,
    String? sortBy,
  }) {
    return DiscoverState(
      experts: experts ?? this.experts,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedRole: selectedRole ?? this.selectedRole,
      liveStatus: liveStatus ?? this.liveStatus,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

final discoverControllerProvider = StateNotifierProvider<DiscoverController, DiscoverState>((ref) {
  return DiscoverController(ref);
});

class DiscoverController extends StateNotifier<DiscoverState> {
  final Ref _ref;
  static const int _limit = 20;
  Timer? _pollTimer;

  DiscoverController(this._ref) : super(DiscoverState()) {
    _initSocketListeners();
    fetchExperts(refresh: true);
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      fetchExperts(refresh: true);
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _initSocketListeners() {
    void handleExpertStatus(dynamic data) {
      if (data is Map) {
        final expertId = (data['expertId'] ?? data['userId'] ?? data['id'] ?? '').toString();
        final newStatus = (data['status'] ?? data['liveStatus'] ?? data['availability'])?.toString();
        if (expertId.isNotEmpty && newStatus != null) {
          _updateExpertStatus(expertId, newStatus);
        }
      }
    }

    SocketManager().on('expert_status_update', handleExpertStatus);
    SocketManager().on('user_status', handleExpertStatus);
  }

  void _updateExpertStatus(String expertId, String status) {
    final updatedExperts = state.experts.map((e) {
      if (e.id == expertId || e.fullName.toLowerCase() == expertId.toLowerCase()) {
        return ExpertModel(
          id: e.id,
          fullName: e.fullName,
          role: e.role,
          liveStatus: status,
          rating: e.rating,
          chatRatePerMin: e.chatRatePerMin,
          callRatePerMin: e.callRatePerMin,
          videoRatePerMin: e.videoRatePerMin,
          profilePhoto: e.profilePhoto,
          totalReviews: e.totalReviews,
          experienceYears: e.experienceYears,
          languages: e.languages,
          specialization: e.specialization,
          shortBio: e.shortBio,
        );
      }
      return e;
    }).toList();
    state = state.copyWith(experts: updatedExperts);
  }

  Future<void> fetchExperts({bool refresh = false}) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final repo = _ref.read(discoverRepositoryProvider);
      final newExperts = await repo.discoverExperts(
        role: state.selectedRole,
        liveStatus: state.liveStatus,
        sortBy: state.sortBy,
        skip: refresh ? 0 : state.experts.length,
        limit: _limit,
      );

      state = state.copyWith(
        isLoading: false,
        experts: refresh ? newExperts : [...state.experts, ...newExperts],
        hasMore: newExperts.length == _limit,
      );
    } catch (e) {
      debugPrint('Error fetching experts in DiscoverController: $e');
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setFilters({String? role, String? status, String? sortBy}) {
    state = state.copyWith(
      selectedRole: role,
      liveStatus: status,
      sortBy: sortBy ?? state.sortBy,
    );
    fetchExperts(refresh: true);
  }
}
