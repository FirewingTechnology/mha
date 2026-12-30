import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/socket/socket_manager.dart';
import '../../../wallet/presentation/controllers/wallet_controller.dart';
import '../../data/models/consultation_models.dart';
import '../../data/repositories/consultation_repository.dart';

class ConsultationState {
  final ConsultationStatus status;
  final ConsultationMode mode;
  final ConsultationRequestModel? request;
  final ConsultationSessionModel? session;
  final ConsultationTickModel? tick;
  final ConsultationReceiptModel? receipt;
  final String warningLevel;
  final String? warningMessage;
  final int waitingSecondsRemaining;
  final int uiElapsedSeconds;
  final int remainingAffordableSeconds;
  final String? errorMessage;
  final bool isEnding;

  ConsultationState({
    this.status = ConsultationStatus.idle,
    this.mode = ConsultationMode.chat,
    this.request,
    this.session,
    this.tick,
    this.receipt,
    this.warningLevel = 'NORMAL',
    this.warningMessage,
    this.waitingSecondsRemaining = 30,
    this.uiElapsedSeconds = 0,
    this.remainingAffordableSeconds = 0,
    this.errorMessage,
    this.isEnding = false,
  });

  ConsultationState copyWith({
    ConsultationStatus? status,
    ConsultationMode? mode,
    ConsultationRequestModel? request,
    bool clearRequest = false,
    ConsultationSessionModel? session,
    bool clearSession = false,
    ConsultationTickModel? tick,
    bool clearTick = false,
    ConsultationReceiptModel? receipt,
    bool clearReceipt = false,
    String? warningLevel,
    String? warningMessage,
    bool clearWarning = false,
    int? waitingSecondsRemaining,
    int? uiElapsedSeconds,
    int? remainingAffordableSeconds,
    String? errorMessage,
    bool clearError = false,
    bool? isEnding,
  }) {
    return ConsultationState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      request: clearRequest ? null : (request ?? this.request),
      session: clearSession ? null : (session ?? this.session),
      tick: clearTick ? null : (tick ?? this.tick),
      receipt: clearReceipt ? null : (receipt ?? this.receipt),
      warningLevel: clearWarning ? 'NORMAL' : (warningLevel ?? this.warningLevel),
      warningMessage: clearWarning ? null : (warningMessage ?? this.warningMessage),
      waitingSecondsRemaining: waitingSecondsRemaining ?? this.waitingSecondsRemaining,
      uiElapsedSeconds: uiElapsedSeconds ?? this.uiElapsedSeconds,
      remainingAffordableSeconds: remainingAffordableSeconds ?? this.remainingAffordableSeconds,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isEnding: isEnding ?? this.isEnding,
    );
  }
}

final consultationControllerProvider =
    StateNotifierProvider<ConsultationController, ConsultationState>((ref) {
  return ConsultationController(ref);
});

class ConsultationController extends StateNotifier<ConsultationState> {
  final Ref _ref;
  Timer? _countdownTimer;
  Timer? _uiTimer;
  Timer? _pingTimer;

  final bool autoConnect;

  ConsultationController(this._ref, {this.autoConnect = true}) : super(ConsultationState()) {
    _initSocketListeners();
  }

  String? _connectedSessionId;
  final List<MapEntry<String, Function(dynamic)>> _boundSocketListeners = [];

  void _bindSocket(SocketManager sm, String event, Function(dynamic) cb) {
    _boundSocketListeners.add(MapEntry(event, cb));
    sm.on(event, cb, autoConnect: autoConnect);
  }

  @override
  void dispose() {
    _stopTimers();
    final sm = SocketManager();
    for (final entry in _boundSocketListeners) {
      sm.off(entry.key, entry.value);
    }
    _boundSocketListeners.clear();
    super.dispose();
  }

  void _stopTimers() {
    _countdownTimer?.cancel();
    _uiTimer?.cancel();
    _pingTimer?.cancel();
  }

  void _initSocketListeners() {
    final sm = SocketManager();

    // 1. Session Accepted
    void handleAccepted(dynamic data) {
      if (!mounted || data is! Map) return;
      _countdownTimer?.cancel();

      final sessData = data['session'] is Map ? data['session'] : data;
      final session = ConsultationSessionModel.fromJson(Map<String, dynamic>.from(sessData));
      final sessionId = session.sessionId;

      if (state.session?.sessionId == sessionId && state.status == ConsultationStatus.active) {
        return;
      }

      state = state.copyWith(
        status: ConsultationStatus.active,
        session: session,
        mode: session.mode,
        clearError: true,
        clearRequest: true,
      );

      if (sessionId.isNotEmpty) {
        _startActiveTimers(sessionId);
        SocketManager().joinConsultation(sessionId);
        markConnected(sessionId);
      }
    }

    _bindSocket(sm, 'consultation_accepted', handleAccepted);
    _bindSocket(sm, 'session.accepted', handleAccepted);
    _bindSocket(sm, 'session_accepted', handleAccepted);
    _bindSocket(sm, 'consultation_started', handleAccepted);
    _bindSocket(sm, 'session.started', handleAccepted);

    // 2. Handle rejection or expiration
    void handleRejected(dynamic data) {
      if (!mounted) return;
      _stopTimers();
      String reason = 'The expert could not accept the request at this time.';
      if (data is Map && data['reason'] != null) {
        reason = data['reason'].toString();
      }
      state = state.copyWith(
        status: ConsultationStatus.rejected,
        errorMessage: reason,
      );
    }

    _bindSocket(sm, 'consultation_rejected', handleRejected);
    _bindSocket(sm, 'session.rejected', handleRejected);
    _bindSocket(sm, 'session.expired', handleRejected);

    // 3. Server-Authoritative Ticker Synchronization
    _bindSocket(sm, 'consultation_tick', (data) {
      if (!mounted || data is! Map) return;
      final tickData = Map<String, dynamic>.from(data);
      final tick = ConsultationTickModel.fromJson(tickData);

      if (state.session != null && tick.sessionId.isNotEmpty && tick.sessionId != state.session!.sessionId) {
        return;
      }

      state = state.copyWith(
        tick: tick,
        warningLevel: tick.warningLevel,
        remainingAffordableSeconds: tick.remainingAffordableSeconds,
        uiElapsedSeconds: tick.elapsedSeconds > 0 ? tick.elapsedSeconds : state.uiElapsedSeconds,
      );

      // Keep wallet balance synchronized
      _ref.read(walletControllerProvider.notifier).updateBalance(tick.availableBalance);
    });

    // 4. Low Balance Warnings
    _bindSocket(sm, 'low_balance_warning', (data) {
      if (!mounted || data is! Map) return;
      final msg = data['message']?.toString() ?? 'Low balance — please recharge to continue.';
      state = state.copyWith(
        warningLevel: 'LOW',
        warningMessage: msg,
      );
    });

    _bindSocket(sm, 'critical_balance_warning', (data) {
      if (!mounted || data is! Map) return;
      final msg = data['message']?.toString() ?? 'Almost out of balance — add money to prevent disconnection.';
      state = state.copyWith(
        warningLevel: 'CRITICAL',
        warningMessage: msg,
      );
    });

    // 5. Auto Termination on Exhausted Wallet
    _bindSocket(sm, 'consultation_auto_terminated', (data) {
      if (!mounted || data is! Map) return;
      _stopTimers();
      final receiptData = data['receipt'] is Map
          ? Map<String, dynamic>.from(data['receipt'])
          : Map<String, dynamic>.from(data);

      final receipt = ConsultationReceiptModel.fromJson(receiptData);
      state = state.copyWith(
        status: ConsultationStatus.ended,
        receipt: receipt,
        warningLevel: 'INSUFFICIENT_BALANCE',
        warningMessage: data['message']?.toString() ?? 'Consultation ended: Wallet balance was exhausted.',
      );
      _ref.read(walletControllerProvider.notifier).fetchAll();
    });

    // 6. Session Ended (User / Pro / Admin)
    _bindSocket(sm, 'consultation_ended', (data) {
      if (!mounted || data is! Map) return;
      _stopTimers();
      final receiptData = data['receipt'] is Map
          ? Map<String, dynamic>.from(data['receipt'])
          : Map<String, dynamic>.from(data);

      final receipt = ConsultationReceiptModel.fromJson(receiptData);
      state = state.copyWith(
        status: ConsultationStatus.ended,
        receipt: receipt,
        isEnding: false,
        clearWarning: true,
      );
      _ref.read(walletControllerProvider.notifier).fetchAll();
    });
  }

  void _startActiveTimers(String sessionId) {
    _stopTimers();
    // 1. Smooth UI counter (1-second presentation ticker)
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && state.status == ConsultationStatus.active) {
        final newElapsed = state.uiElapsedSeconds + 1;
        final newRemaining = state.remainingAffordableSeconds > 0
            ? state.remainingAffordableSeconds - 1
            : 0;
        state = state.copyWith(
          uiElapsedSeconds: newElapsed,
          remainingAffordableSeconds: newRemaining,
        );
      }
    });

    // 2. Authoritative server ping ticker every 5 seconds
    _pingTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (mounted && state.status == ConsultationStatus.active && sessionId.isNotEmpty) {
        try {
          final repo = _ref.read(consultationRepositoryProvider);
          final tick = await repo.pingSession(sessionId);
          if (mounted) {
            state = state.copyWith(
              tick: tick,
              warningLevel: tick.warningLevel,
              remainingAffordableSeconds: tick.remainingAffordableSeconds,
            );
            _ref.read(walletControllerProvider.notifier).updateBalance(tick.availableBalance);
          }
        } catch (_) {}
      }
    });
  }

  /// Initiates a consultation request without pre-debiting funds.
  Future<void> requestConsultation({
    required String expertId,
    required String expertRole,
    required ConsultationMode mode,
    required String expertName,
    String? expertPhoto,
    double ratePerMinute = 15.0,
    String? problemDescription,
  }) async {
    // Validate that user has at least 1 minute of rate in wallet (only if wallet is confirmed loaded)
    final wallet = _ref.read(walletControllerProvider);
    if (wallet.isLoaded && wallet.balance < ratePerMinute) {
      state = state.copyWith(
        status: ConsultationStatus.failed,
        errorMessage: 'Insufficient balance (₹${wallet.balance.toStringAsFixed(2)}). At least ₹${ratePerMinute.toStringAsFixed(2)} required for 1 minute.',
      );
      return;
    }

    state = state.copyWith(
      status: ConsultationStatus.requesting,
      mode: mode,
      clearError: true,
      clearReceipt: true,
      clearWarning: true,
      waitingSecondsRemaining: 30,
      uiElapsedSeconds: 0,
    );

    try {
      final repo = _ref.read(consultationRepositoryProvider);
      final req = await repo.requestConsultation(
        expertId: expertId,
        expertRole: expertRole,
        mode: mode,
        problemDescription: problemDescription,
      );

      state = state.copyWith(
        status: ConsultationStatus.waiting,
        request: req,
        waitingSecondsRemaining: 30,
      );

      _startWaitingCountdown(req.requestId);
    } catch (e) {
      state = state.copyWith(
        status: ConsultationStatus.failed,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void _startWaitingCountdown(String requestId) {
    _countdownTimer?.cancel();
    int ticks = 0;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!mounted) return;
      if (state.status != ConsultationStatus.waiting) {
        timer.cancel();
        return;
      }

      ticks++;
      // Active poll fallback every 2 seconds for guaranteed synchronization
      if (ticks % 2 == 0) {
        try {
          final res = await _ref.read(consultationRepositoryProvider).checkRequestStatus(requestId);
          if (res != null && (res['status'] == 'ACCEPTED' || res['status'] == 'active')) {
            timer.cancel();
            final sessData = res['session'] ?? res;
            final sess = ConsultationSessionModel.fromJson(Map<String, dynamic>.from(sessData));
            state = state.copyWith(
              status: ConsultationStatus.active,
              session: sess,
              clearError: true,
            );
            _startActiveTimers(sess.sessionId);
            markConnected(sess.sessionId);
            return;
          } else if (res != null && (res['status'] == 'REJECTED' || res['status'] == 'EXPIRED')) {
            timer.cancel();
            state = state.copyWith(
              status: ConsultationStatus.rejected,
              errorMessage: res['status'] == 'EXPIRED' ? 'Request timed out.' : 'The professional was unable to accept.',
            );
            return;
          }
        } catch (_) {}
      }

      if (state.waitingSecondsRemaining > 1) {
        state = state.copyWith(waitingSecondsRemaining: state.waitingSecondsRemaining - 1);
      } else {
        timer.cancel();
        state = state.copyWith(
          status: ConsultationStatus.expired,
          errorMessage: 'Request timed out. The professional did not answer in time.',
        );
      }
    });
  }

  /// Cancels an in-flight consultation request.
  Future<void> cancelRequest() async {
    _countdownTimer?.cancel();
    final reqId = state.request?.requestId;
    if (reqId != null) {
      try {
        final repo = _ref.read(consultationRepositoryProvider);
        await repo.cancelRequest(reqId);
      } catch (_) {}
    }
    state = state.copyWith(status: ConsultationStatus.idle, clearRequest: true);
  }

  /// Confirms communication layer readiness to the backend (once per session).
  Future<void> markConnected(String sessionId) async {
    if (sessionId.isEmpty || _connectedSessionId == sessionId) return;
    _connectedSessionId = sessionId;

    try {
      final repo = _ref.read(consultationRepositoryProvider);
      final session = await repo.markConnected(sessionId);
      if (mounted) {
        state = state.copyWith(
          status: ConsultationStatus.active,
          session: session,
        );
        _startActiveTimers(sessionId);
      }
    } catch (e) {
      debugPrint('Mark connected error: $e');
    }
  }

  /// Authoritatively ends the consultation and finalizes billing.
  Future<void> endConsultation({String? sessionId, String reason = 'User ended consultation'}) async {
    if (state.isEnding) return; // Prevent double-tap race conditions
    final sid = sessionId ?? state.session?.sessionId;
    if (sid == null || sid.isEmpty) {
      state = state.copyWith(status: ConsultationStatus.idle);
      return;
    }

    debugPrint('[END_TRACE][CONTROLLER_END] timestamp=${DateTime.now().toIso8601String()} sessionId=$sid');

    // 1. Immediately set state to ending and stop active timers (<1ms)
    state = state.copyWith(isEnding: true, status: ConsultationStatus.ending);
    _stopTimers();

    // 2. Primary Fast-Path: Instant Socket.IO emission to trigger backend finalization in <10ms
    final sm = SocketManager();
    sm.emit('end_consultation', {'sessionId': sid, 'reason': reason});
    sm.emit('session.end', {'sessionId': sid, 'reason': reason});
    sm.emit('consultation:end', {'sessionId': sid, 'reason': reason});

    // 3. Concurrent REST request (ensures disconnected sockets or network interruptions still complete)
    try {
      final repo = _ref.read(consultationRepositoryProvider);
      final receipt = await repo.endSession(sessionId: sid, reason: reason);
      if (mounted) {
        state = state.copyWith(
          status: ConsultationStatus.ended,
          receipt: receipt,
          isEnding: false,
        );
        _ref.read(walletControllerProvider.notifier).fetchAll();
      }
    } catch (e) {
      if (mounted && state.status != ConsultationStatus.ended) {
        state = state.copyWith(
          status: ConsultationStatus.ended,
          isEnding: false,
          errorMessage: e.toString().replaceAll('Exception: ', ''),
        );
        _ref.read(walletControllerProvider.notifier).fetchAll();
      }
    }
  }

  /// Syncs with backend on app resume / reconnect to reconcile state.
  Future<void> syncActiveSession() async {
    try {
      final repo = _ref.read(consultationRepositoryProvider);
      final active = await repo.getMyActiveSession();
      if (active != null && mounted) {
        state = state.copyWith(
          status: active.status,
          session: active,
          mode: active.mode,
        );
        if (active.status == ConsultationStatus.active) {
          _startActiveTimers(active.sessionId);
        }
      }
    } catch (_) {}
  }

  /// Resets state back to idle after viewing receipt.
  void resetToIdle() {
    _stopTimers();
    state = ConsultationState();
  }
}
