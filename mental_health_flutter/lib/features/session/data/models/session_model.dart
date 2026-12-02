class SessionModel {
  final String sessionId;
  final String userId;
  final String? userName;
  final String? userAvatar;
  final String? expertId;
  final String? expertName;
  final String sessionType;
  final String status;
  final double ratePerMinute;
  final double reservedAmount;
  final int queuePosition;
  final bool inQueue;
  final int elapsedSeconds;
  final double estimatedCost;
  final String? startTime;

  SessionModel({
    required this.sessionId,
    required this.userId,
    this.userName,
    this.userAvatar,
    this.expertId,
    this.expertName,
    required this.sessionType,
    required this.status,
    required this.ratePerMinute,
    this.reservedAmount = 0.0,
    this.queuePosition = 0,
    this.inQueue = false,
    this.elapsedSeconds = 0,
    this.estimatedCost = 0.0,
    this.startTime,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['sessionStatus'] ?? json['status']) == 'success'
        ? 'initiated'
        : (json['sessionStatus'] ?? json['status'] ?? json['message'] ?? 'initiated').toString();

    return SessionModel(
      sessionId: (json['sessionId'] ?? json['session_id'] ?? json['room'] ?? '').toString(),
      userId: (json['userId'] ?? json['user_id'] ?? '').toString(),
      userName: json['userName'] ?? json['userDisplayName'] ?? json['user_display_name'],
      userAvatar: json['userAvatar'] ?? json['user_avatar'],
      expertId: json['expertId']?.toString() ?? json['expert_id']?.toString(),
      expertName: json['expertName'] ?? json['expert_name'],
      sessionType: (json['sessionType'] ?? json['session_type'] ?? 'chat').toString(),
      status: rawStatus,
      ratePerMinute: (json['ratePerMinute'] as num?)?.toDouble() ??
          (json['rate_per_minute'] as num?)?.toDouble() ??
          0.0,
      reservedAmount: (json['reservedAmount'] as num?)?.toDouble() ??
          (json['reserved_amount'] as num?)?.toDouble() ??
          0.0,
      queuePosition: json['queueStatus']?['position'] ?? json['queuePosition'] ?? 0,
      inQueue: json['queueStatus']?['inQueue'] ?? json['inQueue'] ?? false,
      elapsedSeconds: (json['elapsedSeconds'] as num?)?.toInt() ?? (json['durationSec'] as num?)?.toInt() ?? 0,
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble() ?? (json['totalCost'] as num?)?.toDouble() ?? 0.0,
      startTime: json['startTime']?.toString(),
    );
  }

  SessionModel copyWith({
    String? status,
    int? queuePosition,
    bool? inQueue,
    int? elapsedSeconds,
    double? estimatedCost,
    String? expertName,
    String? userName,
  }) {
    return SessionModel(
      sessionId: sessionId,
      userId: userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar,
      expertId: expertId,
      expertName: expertName ?? this.expertName,
      sessionType: sessionType,
      status: status ?? this.status,
      ratePerMinute: ratePerMinute,
      reservedAmount: reservedAmount,
      queuePosition: queuePosition ?? this.queuePosition,
      inQueue: inQueue ?? this.inQueue,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      startTime: startTime,
    );
  }
}
