import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/socket/socket_manager.dart';

class IncomingSessionRequest {
  final String sessionId;   // requestId (REQ-XXXXX) — used to call accept API
  final String liveSessionId; // real session ID (SES-XXXXX) — used as roomId after accept
  final String sessionType;
  final String userId;
  final String userDisplayName;
  final String? userAvatar;
  final double ratePerMinute;
  final DateTime expiresAt;

  IncomingSessionRequest({
    required this.sessionId,
    this.liveSessionId = '',
    required this.sessionType,
    required this.userId,
    required this.userDisplayName,
    this.userAvatar,
    required this.ratePerMinute,
    required this.expiresAt,
  });

  factory IncomingSessionRequest.fromJson(Map<String, dynamic> json) {
    DateTime exp;
    if (json['expiresAt'] != null || json['expires_at'] != null) {
      try {
        exp = DateTime.parse(json['expiresAt'] ?? json['expires_at']);
      } catch (_) {
        exp = DateTime.now().add(const Duration(seconds: 30));
      }
    } else {
      exp = DateTime.now().add(const Duration(seconds: 30));
    }

    final sId = (json['requestId'] ?? json['request_id'] ?? json['sessionId'] ?? json['session_id'] ?? '').toString();
    final uName = (json['userName'] ?? json['user_name'] ?? json['userDisplayName'] ?? json['user_display_name'] ?? json['fullName'] ?? json['name'] ?? 'Client').toString();

    return IncomingSessionRequest(
      sessionId: sId,
      liveSessionId: '',
      sessionType: (json['sessionType'] ?? json['session_type'] ?? json['mode'] ?? 'chat').toString(),
      userId: (json['userId'] ?? json['user_id'] ?? json['patientId'] ?? json['patient_id'] ?? '').toString(),
      userDisplayName: uName,
      userAvatar: json['userAvatar'] ?? json['user_avatar'] ?? json['profilePicture'] ?? json['avatar'],
      ratePerMinute: (json['ratePerMinute'] as num?)?.toDouble() ??
          (json['rate_per_minute'] as num?)?.toDouble() ??
          15.0,
      expiresAt: exp,
    );
  }

  IncomingSessionRequest withLiveSessionId(String id) => IncomingSessionRequest(
    sessionId: sessionId,
    liveSessionId: id,
    sessionType: sessionType,
    userId: userId,
    userDisplayName: userDisplayName,
    userAvatar: userAvatar,
    ratePerMinute: ratePerMinute,
    expiresAt: expiresAt,
  );
}

class ExpertDashboardState {
  final String status; // 'online' | 'offline' | 'busy' | 'break' | 'in_chat' | 'in_call'
  final bool isUpdatingStatus;
  final double todayEarnings;
  final double rating;
  final int totalSessionsToday;
  final double walletBalance;
  final double callRatePerMin;
  final double chatRatePerMin;
  final bool isLoading;
  final String? errorMessage;
  final String? activeQueueUser;
  final IncomingSessionRequest? incomingRequest;

  const ExpertDashboardState({
    this.status = 'online',
    this.isUpdatingStatus = false,
    this.todayEarnings = 0.0,
    this.rating = 5.0,
    this.totalSessionsToday = 0,
    this.walletBalance = 0.0,
    this.callRatePerMin = 25.0,
    this.chatRatePerMin = 15.0,
    this.isLoading = false,
    this.errorMessage,
    this.activeQueueUser,
    this.incomingRequest,
  });

  ExpertDashboardState copyWith({
    String? status,
    bool? isUpdatingStatus,
    double? todayEarnings,
    double? rating,
    int? totalSessionsToday,
    double? walletBalance,
    double? callRatePerMin,
    double? chatRatePerMin,
    bool? isLoading,
    String? errorMessage,
    String? activeQueueUser,
    IncomingSessionRequest? incomingRequest,
    bool clearIncomingRequest = false,
    bool clearError = false,
  }) {
    return ExpertDashboardState(
      status: status ?? this.status,
      isUpdatingStatus: isUpdatingStatus ?? this.isUpdatingStatus,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      rating: rating ?? this.rating,
      totalSessionsToday: totalSessionsToday ?? this.totalSessionsToday,
      walletBalance: walletBalance ?? this.walletBalance,
      callRatePerMin: callRatePerMin ?? this.callRatePerMin,
      chatRatePerMin: chatRatePerMin ?? this.chatRatePerMin,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      activeQueueUser: activeQueueUser ?? this.activeQueueUser,
      incomingRequest: clearIncomingRequest ? null : (incomingRequest ?? this.incomingRequest),
    );
  }
}

final expertDashboardControllerProvider =
    StateNotifierProvider<ExpertDashboardController, ExpertDashboardState>((ref) {
  return ExpertDashboardController(ref);
});

class ExpertDashboardController extends StateNotifier<ExpertDashboardState> {
  final Ref ref;
  Timer? _pollTimer;

  ExpertDashboardController(this.ref) : super(const ExpertDashboardState()) {
    _initSocketListeners();
    fetchDashboardStats();
    _startPendingRequestsPoll();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _startPendingRequestsPoll() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _pollPendingRequests();
    });
  }

  Future<void> _pollPendingRequests() async {
    if (state.status != 'online' && state.status != 'available') return;
    
    // Auto-clear expired incoming requests so new ones can be received
    if (state.incomingRequest != null) {
      if (DateTime.now().isAfter(state.incomingRequest!.expiresAt)) {
        state = state.copyWith(clearIncomingRequest: true);
      } else {
        return;
      }
    }

    try {
      final dio = ApiClient().dio;
      final res = await dio.get('/live_sessions/pending_for_expert');
      if (res.statusCode == 200 && res.data is Map) {
        final data = res.data as Map;
        if (data['hasPending'] == true && data['request'] is Map) {
          final req = IncomingSessionRequest.fromJson(Map<String, dynamic>.from(data['request']));
          if (state.incomingRequest?.sessionId != req.sessionId) {
            state = state.copyWith(incomingRequest: req);
          }
        }
      }
    } catch (_) {}
  }

  void _initSocketListeners() {
    final sm = SocketManager();

    void handleIncoming(dynamic data) {
      if (data is Map) {
        final req = IncomingSessionRequest.fromJson(Map<String, dynamic>.from(data));
        state = state.copyWith(incomingRequest: req);
      }
    }

    sm.on('session.created', handleIncoming);
    sm.on('session_created', handleIncoming);
    sm.on('consultation_request', handleIncoming);
    sm.on('incoming_consultation', handleIncoming);
    sm.on('session_request', handleIncoming);
    sm.on('live_session_request', handleIncoming);

    sm.on('session.ended', (data) {
      if (data is Map) {
        final sid = (data['sessionId'] ?? data['session_id'])?.toString();
        if (state.incomingRequest?.sessionId == sid) {
          state = state.copyWith(clearIncomingRequest: true);
        }
        if (state.status == 'in_chat' || state.status == 'in_call' || state.status == 'busy') {
          state = state.copyWith(status: 'online');
        }
        fetchDashboardStats();
      }
    });

    sm.on('consultation_ended', (data) {
      if (state.status == 'in_chat' || state.status == 'in_call' || state.status == 'busy') {
        state = state.copyWith(status: 'online');
      }
      fetchDashboardStats();
    });

    sm.on('session.rejected', (data) {
      if (data is Map) {
        final sid = (data['sessionId'] ?? data['session_id'])?.toString();
        if (state.incomingRequest?.sessionId == sid) {
          state = state.copyWith(clearIncomingRequest: true);
        }
      }
    });

    sm.on('session.expired', (data) {
      if (data is Map) {
        final sid = (data['sessionId'] ?? data['session_id'])?.toString();
        if (state.incomingRequest?.sessionId == sid) {
          state = state.copyWith(clearIncomingRequest: true);
        }
      }
    });
  }

  Future<void> fetchDashboardStats() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final dio = ApiClient().dio;
      
      // 1. Fetch live analytics
      final response = await dio.get('/expert/analytics/dashboard');
      double todayRev = 0.0;
      int sessToday = 0;
      
      if (response.data != null && response.data['analytics'] != null) {
        final analytics = response.data['analytics'];
        final rev = analytics['revenue'] ?? {};
        final sess = analytics['sessions'] ?? {};

        todayRev = (rev['today'] as num?)?.toDouble() ?? 0.0;
        sessToday = (sess['totalSessions'] as num?)?.toInt() ?? 0;
      }

      // 2. Fetch real wallet balance
      double walletBal = 0.0;
      try {
        final walletRes = await dio.get('/wallet/balance');
        if (walletRes.data != null) {
          walletBal = (walletRes.data['balance'] as num?)?.toDouble() ??
              (walletRes.data['walletBalance'] as num?)?.toDouble() ?? 0.0;
        }
      } catch (_) {}

      state = state.copyWith(
        isLoading: false,
        todayEarnings: todayRev,
        walletBalance: walletBal,
        totalSessionsToday: sessToday,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<String> acceptRequest(String sessionId) async {
    String liveSessionId = sessionId; // fallback to requestId if API fails

    // 1. Send HTTP request to backend to transition status and get real sessionId
    try {
      final dio = ApiClient().dio;
      final resp = await dio.post(
        '/live_sessions/accept',
        data: {'requestId': sessionId, 'sessionId': sessionId},
      );
      final realId = (resp.data?['sessionId'] ?? '').toString();
      if (realId.isNotEmpty) liveSessionId = realId;
    } catch (_) {}

    // 2. Store the real session ID so the expert ChatDetailScreen uses it as roomId
    if (state.incomingRequest != null) {
      state = state.copyWith(
        incomingRequest: state.incomingRequest!.withLiveSessionId(liveSessionId),
      );
    }

    // 3. Join consultation room and emit Socket.IO events for instantaneous real-time sync
    SocketManager().joinConsultation(liveSessionId);
    SocketManager().emit('session.accept', {'sessionId': sessionId, 'requestId': sessionId});
    SocketManager().emit('consultation_accept', {'sessionId': sessionId, 'requestId': sessionId});
    final sessType = state.incomingRequest?.sessionType ?? 'chat';
    state = state.copyWith(
      clearIncomingRequest: false, // keep it so UI can read liveSessionId
      status: sessType == 'chat' ? 'in_chat' : 'in_call',
    );
    return liveSessionId;
  }

  void clearIncomingRequest() {
    state = state.copyWith(clearIncomingRequest: true);
  }

  Future<void> declineRequest(String sessionId) async {
    try {
      final dio = ApiClient().dio;
      await dio.post(
        '/live_sessions/reject',
        data: {'requestId': sessionId, 'sessionId': sessionId, 'reason': 'Professional unavailable'},
      );
    } catch (_) {}

    SocketManager().emit('session.reject', {'sessionId': sessionId, 'requestId': sessionId});
    SocketManager().emit('consultation_reject', {'sessionId': sessionId, 'requestId': sessionId});
    state = state.copyWith(clearIncomingRequest: true);
  }

  Future<bool> toggleOnlineStatus(String newStatus) async {
    if (state.isUpdatingStatus) return false;
    state = state.copyWith(isUpdatingStatus: true, status: newStatus);

    try {
      final dio = ApiClient().dio;
      await dio.post(
        '/live_sessions/set_status',
        data: {'status': newStatus},
      );
      SocketManager().emit('expert_status_update', {
        'status': newStatus,
        'liveStatus': newStatus,
        'availability': newStatus,
        'isOnline': newStatus == 'online'
      });
      state = state.copyWith(isUpdatingStatus: false);
      return true;
    } catch (e) {
      SocketManager().emit('expert_status_update', {
        'status': newStatus,
        'liveStatus': newStatus,
        'availability': newStatus,
        'isOnline': newStatus == 'online'
      });
      state = state.copyWith(
        isUpdatingStatus: false,
        status: newStatus, 
      );
      return true;
    }
  }

  void updateRates(double callRate, double chatRate) {
    state = state.copyWith(
      callRatePerMin: callRate,
      chatRatePerMin: chatRate,
    );
  }
}
