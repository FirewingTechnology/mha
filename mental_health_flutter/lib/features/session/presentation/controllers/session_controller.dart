import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:mental_health_flutter/features/session/data/repositories/session_repository_impl.dart';
import '../../../../core/socket/socket_manager.dart';
import '../../../../core/network/api_client.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mental_health_flutter/features/session/data/models/session_model.dart';

class SessionState {
  final SessionModel? currentSession;
  final bool isInitiating;
  final String? errorMessage;
  final String? joinUrl;
  final bool isInsufficientBalance;
  final double? requiredBalance;
  final double? availableBalance;
  final double? neededBalance;
  final String? lowBalanceWarning;
  final int? estimatedMinutesRemaining;

  SessionState({
    this.currentSession,
    this.isInitiating = false,
    this.errorMessage,
    this.joinUrl,
    this.isInsufficientBalance = false,
    this.requiredBalance,
    this.availableBalance,
    this.neededBalance,
    this.lowBalanceWarning,
    this.estimatedMinutesRemaining,
  });

  SessionState copyWith({
    SessionModel? currentSession,
    bool? isInitiating,
    String? errorMessage,
    bool clearError = false,
    String? joinUrl,
    bool clearJoinUrl = false,
    bool? isInsufficientBalance,
    double? requiredBalance,
    double? availableBalance,
    double? neededBalance,
    String? lowBalanceWarning,
    bool clearLowBalance = false,
    int? estimatedMinutesRemaining,
  }) {
    return SessionState(
      currentSession: currentSession ?? this.currentSession,
      isInitiating: isInitiating ?? this.isInitiating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      joinUrl: clearJoinUrl ? null : (joinUrl ?? this.joinUrl),
      isInsufficientBalance: isInsufficientBalance ?? this.isInsufficientBalance,
      requiredBalance: requiredBalance ?? this.requiredBalance,
      availableBalance: availableBalance ?? this.availableBalance,
      neededBalance: neededBalance ?? this.neededBalance,
      lowBalanceWarning: clearLowBalance ? null : (lowBalanceWarning ?? this.lowBalanceWarning),
      estimatedMinutesRemaining: clearLowBalance ? null : (estimatedMinutesRemaining ?? this.estimatedMinutesRemaining),
    );
  }
}

final sessionControllerProvider = StateNotifierProvider<SessionController, SessionState>((ref) {
  return SessionController(ref);
});

class SessionController extends StateNotifier<SessionState> {
  final Ref _ref;
  Timer? _heartbeatTimer;

  SessionController(this._ref) : super(SessionState()) {
    _initSocketListeners();
  }

  void _initSocketListeners() {
    final sm = SocketManager();

    sm.on('session.accepted', (data) {
      if (data is Map) {
        final incomingId = (data['sessionId'] ?? data['session_id'])?.toString();
        if (incomingId != null && incomingId.isNotEmpty) {
          sm.joinConsultation(incomingId);
        }
        if (incomingId == state.currentSession?.sessionId || state.currentSession == null) {
          final sessionType = data['sessionType'] ?? data['session_type'] ?? state.currentSession?.sessionType ?? 'chat';
          final rate = (data['ratePerMinute'] as num?)?.toDouble() ?? state.currentSession?.ratePerMinute ?? 15.0;
          final expertName = data['expertName']?.toString();
          
          state = state.copyWith(
            currentSession: (state.currentSession ?? SessionModel(
              sessionId: incomingId ?? '',
              userId: _ref.read(authControllerProvider).user?.id ?? '',
              expertId: data['expertId']?.toString(),
              sessionType: sessionType,
              status: 'active',
              ratePerMinute: rate,
            )).copyWith(
              status: 'active',
              expertName: expertName,
            ),
            joinUrl: data['joinUrl'],
          );
          _startHeartbeat();
        }
      }
    });

    sm.on('session.ended', (data) {
      if (data is Map) {
        final incomingId = (data['sessionId'] ?? data['session_id'])?.toString();
        if (incomingId == state.currentSession?.sessionId || state.currentSession != null) {
          _stopHeartbeat();
          state = state.copyWith(
            currentSession: state.currentSession?.copyWith(status: 'ended'),
          );
        }
      }
    });

    sm.on('session.rejected', (data) {
      if (data is Map) {
        _stopHeartbeat();
        final reason = data['reason']?.toString() ?? 'Expert is unavailable right now.';
        state = state.copyWith(
          currentSession: state.currentSession?.copyWith(status: 'rejected'),
          errorMessage: reason,
        );
      }
    });

    sm.on('session.expired', (data) {
      if (data is Map) {
        _stopHeartbeat();
        final reason = data['reason']?.toString() ?? 'Request timed out. Hold refunded.';
        state = state.copyWith(
          currentSession: state.currentSession?.copyWith(status: 'expired'),
          errorMessage: reason,
        );
      }
    });

    sm.on('wallet.low', (data) {
      if (data is Map) {
        final warning = data['message']?.toString() ?? 'Wallet balance is running low.';
        final mins = (data['estimatedMinutesRemaining'] as num?)?.toInt() ?? 2;
        state = state.copyWith(
          lowBalanceWarning: warning,
          estimatedMinutesRemaining: mins,
        );
      }
    });

    sm.on('queue.updated', (data) {
      if (data is Map) {
        final position = data['position'];
        if (position != null && state.currentSession != null) {
          state = state.copyWith(
            currentSession: state.currentSession!.copyWith(queuePosition: position),
          );
        }
      }
    });
  }

  Future<void> startSession({
    required String expertId,
    required String sessionType,
    required double ratePerMinute,
    required String expertRole,
    String? expertName,
  }) async {
    state = state.copyWith(
      isInitiating: true,
      clearError: true,
      clearJoinUrl: true,
      isInsufficientBalance: false,
    );

    try {
      final user = _ref.read(authControllerProvider).user;
      final patientId = user?.patientId ?? user?.id ?? '';
      final userId = user?.id ?? '';
      
      final repo = _ref.read(sessionRepositoryProvider);
      final session = await repo.startSession(
        expertId: expertId,
        sessionType: sessionType,
        ratePerMinute: ratePerMinute,
        expertRole: expertRole,
        patientId: patientId,
        userId: userId,
      );

      final enrichedSession = session.copyWith(
        expertName: expertName ?? session.expertName,
      );

      state = state.copyWith(
        isInitiating: false,
        currentSession: enrichedSession,
        isInsufficientBalance: false,
      );

      _startHeartbeat();
    } catch (e) {
      final errStr = e.toString();
      double? req;
      double? avail;
      double? need;

      // Extract JSON details if present from Dio exception
      if (errStr.contains('INSUFFICIENT_BALANCE') || errStr.toLowerCase().contains('insufficient balance')) {
        need = ratePerMinute * 5;
        state = state.copyWith(
          isInitiating: false,
          isInsufficientBalance: true,
          requiredBalance: req ?? (ratePerMinute * 5),
          availableBalance: avail ?? 0.0,
          neededBalance: need,
          errorMessage: 'Insufficient balance. Please add funds to start this session.',
        );
      } else {
        final cleanMsg = errStr.replaceAll(RegExp(r'^Exception:\s*'), '');
        state = state.copyWith(
          isInitiating: false,
          errorMessage: cleanMsg,
          isInsufficientBalance: false,
        );
      }
    }
  }

  Future<void> syncAuthoritativeSession(String sessionId) async {
    try {
      final dio = ApiClient().dio;
      final res = await dio.get('/live_sessions/$sessionId');
      if (res.data != null && res.data['success'] == true) {
        final model = SessionModel.fromJson(res.data);
        state = state.copyWith(currentSession: model);
        if (model.status == 'active') {
          _startHeartbeat();
        }
      }
    } catch (_) {}
  }

  Future<void> endSession() async {
    final sid = state.currentSession?.sessionId;
    if (sid != null && sid.isNotEmpty) {
      _stopHeartbeat();
      final sm = SocketManager();
      sm.emit('session.end', {'sessionId': sid});
      try {
        await ApiClient().dio.post('/live_sessions/end', data: {
          'sessionId': sid,
          'reason': 'User ended consultation',
        });
      } catch (_) {}
      state = state.copyWith(
        currentSession: state.currentSession!.copyWith(status: 'ended'),
      );
    }
  }

  Future<void> joinVideoCall() async {
    if (state.joinUrl != null) {
      final url = Uri.parse(state.joinUrl!);
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        state = state.copyWith(errorMessage: 'Could not launch video call URL');
      }
    }
  }

  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      final sid = state.currentSession?.sessionId;
      if (sid != null && (state.currentSession?.status == 'active' || state.currentSession?.status == 'initiated')) {
        SocketManager().emit('session.heartbeat', {'sessionId': sid});
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  void clearSession() {
    _stopHeartbeat();
    state = SessionState();
  }

  @override
  void dispose() {
    _stopHeartbeat();
    super.dispose();
  }
}
