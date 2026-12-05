
enum ConsultationMode { chat, voice, video }

enum ConsultationStatus {
  idle,
  requesting,
  waiting,
  accepted,
  connecting,
  active,
  ending,
  ended,
  rejected,
  expired,
  failed,
}

class ConsultationRequestModel {
  final String requestId;
  final String userId;
  final String expertId;
  final String expertRole;
  final ConsultationMode mode;
  final double ratePerMinute;
  final String status;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final String? expertName;
  final String? expertPhoto;

  ConsultationRequestModel({
    required this.requestId,
    required this.userId,
    required this.expertId,
    required this.expertRole,
    required this.mode,
    required this.ratePerMinute,
    required this.status,
    required this.createdAt,
    this.expiresAt,
    this.expertName,
    this.expertPhoto,
  });

  factory ConsultationRequestModel.fromJson(Map<String, dynamic> json) {
    ConsultationMode parseMode(String? m) {
      final modeStr = (m ?? 'chat').toLowerCase();
      if (modeStr == 'voice' || modeStr == 'call') return ConsultationMode.voice;
      if (modeStr == 'video') return ConsultationMode.video;
      return ConsultationMode.chat;
    }

    return ConsultationRequestModel(
      requestId: (json['requestId'] ?? json['request_id'] ?? '').toString(),
      userId: (json['userId'] ?? json['user_id'] ?? '').toString(),
      expertId: (json['expertId'] ?? json['expert_id'] ?? '').toString(),
      expertRole: (json['expertRole'] ?? json['expert_role'] ?? 'counselor').toString(),
      mode: parseMode(json['sessionType'] ?? json['mode']),
      ratePerMinute: (json['ratePerMinute'] as num?)?.toDouble() ??
          (json['rate_per_minute'] as num?)?.toDouble() ??
          15.0,
      status: (json['status'] ?? 'PENDING').toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'].toString())
          : null,
      expertName: json['expertName']?.toString(),
      expertPhoto: json['expertPhoto']?.toString(),
    );
  }
}

class ConsultationSessionModel {
  final String sessionId;
  final String? requestId;
  final String userId;
  final String expertId;
  final String expertName;
  final String? expertPhoto;
  final String expertRole;
  final ConsultationMode mode;
  final ConsultationStatus status;
  final double ratePerMinute;
  final int? rateSnapshotPaise;
  final int? platformCommissionPercent;
  final DateTime? connectedAt;
  final DateTime? billingStartedAt;
  final DateTime? endedAt;
  final int durationSeconds;
  final int durationMinutes;
  final double totalAmount;
  final double professionalAmount;
  final double platformCommission;
  final String reconciliationStatus;
  final String? transactionId;
  final String? terminationReason;
  final String? zegoToken;

  ConsultationSessionModel({
    required this.sessionId,
    this.requestId,
    required this.userId,
    required this.expertId,
    required this.expertName,
    this.expertPhoto,
    required this.expertRole,
    required this.mode,
    required this.status,
    required this.ratePerMinute,
    this.rateSnapshotPaise,
    this.platformCommissionPercent,
    this.connectedAt,
    this.billingStartedAt,
    this.endedAt,
    this.durationSeconds = 0,
    this.durationMinutes = 0,
    this.totalAmount = 0.0,
    this.professionalAmount = 0.0,
    this.platformCommission = 0.0,
    this.reconciliationStatus = 'MATCHED',
    this.transactionId,
    this.terminationReason,
    this.zegoToken,
  });

  factory ConsultationSessionModel.fromJson(Map<String, dynamic> json) {
    ConsultationMode parseMode(String? m) {
      final modeStr = (m ?? 'chat').toLowerCase();
      if (modeStr == 'voice' || modeStr == 'call') return ConsultationMode.voice;
      if (modeStr == 'video') return ConsultationMode.video;
      return ConsultationMode.chat;
    }

    ConsultationStatus parseStatus(String? s) {
      final st = (s ?? 'idle').toLowerCase();
      switch (st) {
        case 'pending':
        case 'initiated':
        case 'waiting_for_expert':
          return ConsultationStatus.waiting;
        case 'accepted':
          return ConsultationStatus.accepted;
        case 'connecting':
          return ConsultationStatus.connecting;
        case 'active':
          return ConsultationStatus.active;
        case 'ending':
          return ConsultationStatus.ending;
        case 'completed':
        case 'terminated':
        case 'ended':
          return ConsultationStatus.ended;
        case 'rejected':
          return ConsultationStatus.rejected;
        case 'expired':
          return ConsultationStatus.expired;
        case 'failed':
          return ConsultationStatus.failed;
        default:
          return ConsultationStatus.idle;
      }
    }

    return ConsultationSessionModel(
      sessionId: (json['sessionId'] ?? json['session_id'] ?? json['_id'] ?? '').toString(),
      requestId: json['requestId']?.toString() ?? json['request_id']?.toString(),
      userId: (json['userId'] ?? json['user_id'] ?? '').toString(),
      expertId: (json['expertId'] ?? json['expert_id'] ?? '').toString(),
      expertName: (json['expertName'] ?? json['expert_name'] ?? 'Professional').toString(),
      expertPhoto: json['expertPhoto']?.toString() ?? json['profilePhoto']?.toString(),
      expertRole: (json['expertRole'] ?? json['expert_role'] ?? 'Counselor').toString(),
      zegoToken: (json['zegoCallerToken'] ?? json['zegoToken'] ?? json['token'])?.toString(),
      mode: parseMode(json['mode'] ?? json['sessionType']),
      status: parseStatus(json['status'] ?? json['sessionStatus']),
      ratePerMinute: (json['ratePerMinute'] as num?)?.toDouble() ??
          (json['rate_per_minute'] as num?)?.toDouble() ??
          15.0,
      rateSnapshotPaise: (json['rateSnapshotPaise'] as num?)?.toInt(),
      platformCommissionPercent: (json['platformCommissionPercent'] as num?)?.toInt(),
      connectedAt: json['connectedAt'] != null
          ? DateTime.tryParse(json['connectedAt'].toString())
          : null,
      billingStartedAt: json['billingStartedAt'] != null
          ? DateTime.tryParse(json['billingStartedAt'].toString())
          : null,
      endedAt: json['endedAt'] != null
          ? DateTime.tryParse(json['endedAt'].toString())
          : null,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ??
          (json['durationSec'] as num?)?.toInt() ??
          0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ??
          (json['billableMinutes'] as num?)?.toInt() ??
          0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ??
          (json['totalCost'] as num?)?.toDouble() ??
          0.0,
      professionalAmount: (json['professionalAmount'] as num?)?.toDouble() ?? 0.0,
      platformCommission: (json['platformCommission'] as num?)?.toDouble() ?? 0.0,
      reconciliationStatus: (json['reconciliationStatus'] ?? 'MATCHED').toString(),
      transactionId: json['transactionId']?.toString(),
      terminationReason: json['terminationReason']?.toString(),
    );
  }

  ConsultationSessionModel copyWith({
    ConsultationStatus? status,
    int? durationSeconds,
    int? durationMinutes,
    double? totalAmount,
    double? professionalAmount,
    double? platformCommission,
    String? reconciliationStatus,
    String? transactionId,
    String? terminationReason,
  }) {
    return ConsultationSessionModel(
      sessionId: sessionId,
      requestId: requestId,
      userId: userId,
      expertId: expertId,
      expertName: expertName,
      expertPhoto: expertPhoto,
      expertRole: expertRole,
      mode: mode,
      status: status ?? this.status,
      ratePerMinute: ratePerMinute,
      rateSnapshotPaise: rateSnapshotPaise,
      platformCommissionPercent: platformCommissionPercent,
      connectedAt: connectedAt,
      billingStartedAt: billingStartedAt,
      endedAt: endedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      totalAmount: totalAmount ?? this.totalAmount,
      professionalAmount: professionalAmount ?? this.professionalAmount,
      platformCommission: platformCommission ?? this.platformCommission,
      reconciliationStatus: reconciliationStatus ?? this.reconciliationStatus,
      transactionId: transactionId ?? this.transactionId,
      terminationReason: terminationReason ?? this.terminationReason,
    );
  }
}

class ConsultationReceiptModel {
  final String sessionId;
  final int durationMinutes;
  final int durationSeconds;
  final double grossAmount;
  final double professionalAmount;
  final double platformCommission;
  final String? transactionId;
  final double? newBalance;
  final String reconciliationStatus;
  final String? terminationReason;
  final ConsultationMode mode;
  final double ratePerMinute;
  final String expertName;
  final String expertRole;

  ConsultationReceiptModel({
    required this.sessionId,
    required this.durationMinutes,
    this.durationSeconds = 0,
    required this.grossAmount,
    required this.professionalAmount,
    required this.platformCommission,
    this.transactionId,
    this.newBalance,
    required this.reconciliationStatus,
    this.terminationReason,
    this.mode = ConsultationMode.chat,
    this.ratePerMinute = 15.0,
    this.expertName = 'Professional',
    this.expertRole = 'Counselor',
  });

  factory ConsultationReceiptModel.fromJson(Map<String, dynamic> json) {
    ConsultationMode parseMode(String? m) {
      final modeStr = (m ?? 'chat').toLowerCase();
      if (modeStr == 'voice' || modeStr == 'call') return ConsultationMode.voice;
      if (modeStr == 'video') return ConsultationMode.video;
      return ConsultationMode.chat;
    }

    return ConsultationReceiptModel(
      sessionId: (json['sessionId'] ?? json['session_id'] ?? '').toString(),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ??
          (json['billableMinutes'] as num?)?.toInt() ??
          0,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      grossAmount: (json['grossAmount'] as num?)?.toDouble() ??
          (json['totalAmount'] as num?)?.toDouble() ??
          (json['totalCost'] as num?)?.toDouble() ??
          0.0,
      professionalAmount: (json['professionalAmount'] as num?)?.toDouble() ??
          (json['professionalEarning'] as num?)?.toDouble() ??
          0.0,
      platformCommission: (json['platformCommission'] as num?)?.toDouble() ?? 0.0,
      transactionId: json['transactionId']?.toString() ?? json['professionalTransactionId']?.toString(),
      newBalance: (json['newBalance'] as num?)?.toDouble() ??
          (json['userNewBalance'] as num?)?.toDouble() ??
          (json['expertNewBalance'] as num?)?.toDouble(),
      reconciliationStatus: (json['reconciliationStatus'] ?? 'MATCHED').toString(),
      terminationReason: json['terminationReason']?.toString() ?? json['reason']?.toString(),
      mode: parseMode(json['mode'] ?? json['sessionType']),
      ratePerMinute: (json['ratePerMinute'] as num?)?.toDouble() ?? 15.0,
      expertName: (json['expertName'] ?? 'Professional').toString(),
      expertRole: (json['expertRole'] ?? 'Counselor').toString(),
    );
  }
}

class ConsultationTickModel {
  final String sessionId;
  final int elapsedSeconds;
  final int billableMinutes;
  final double accruedCost;
  final int? accruedCostPaise;
  final double availableBalance;
  final int? walletBalancePaise;
  final double? remainingBalance;
  final int? remainingBalancePaise;
  final int remainingAffordableMinutes;
  final int remainingAffordableSeconds;
  final double? ratePerMinute;
  final int? rateSnapshotPaise;
  final String warningLevel; // NORMAL | LOW | CRITICAL | INSUFFICIENT_BALANCE
  final String? sessionStatus;
  final String? serverTimestamp;
  final String? connectedAt;
  final String? billingStartedAt;

  ConsultationTickModel({
    required this.sessionId,
    required this.elapsedSeconds,
    required this.billableMinutes,
    required this.accruedCost,
    this.accruedCostPaise,
    required this.availableBalance,
    this.walletBalancePaise,
    this.remainingBalance,
    this.remainingBalancePaise,
    required this.remainingAffordableMinutes,
    this.remainingAffordableSeconds = 0,
    this.ratePerMinute,
    this.rateSnapshotPaise,
    required this.warningLevel,
    this.sessionStatus,
    this.serverTimestamp,
    this.connectedAt,
    this.billingStartedAt,
  });

  factory ConsultationTickModel.fromJson(Map<String, dynamic> json) {
    final remMin = (json['remainingAffordableMinutes'] as num?)?.toInt() ?? 0;
    final remSec = (json['remainingAffordableSeconds'] as num?)?.toInt() ?? (remMin * 60);

    return ConsultationTickModel(
      sessionId: (json['sessionId'] ?? json['session_id'] ?? '').toString(),
      elapsedSeconds: (json['elapsedSeconds'] as num?)?.toInt() ??
          (json['durationSec'] as num?)?.toInt() ??
          0,
      billableMinutes: (json['billableMinutes'] as num?)?.toInt() ?? 0,
      accruedCost: (json['accruedCost'] as num?)?.toDouble() ??
          (json['currentCost'] as num?)?.toDouble() ??
          0.0,
      accruedCostPaise: (json['accruedCostPaise'] as num?)?.toInt() ??
          (json['accruedAmountPaise'] as num?)?.toInt(),
      availableBalance: (json['availableBalance'] as num?)?.toDouble() ??
          (json['remainingBalance'] as num?)?.toDouble() ??
          0.0,
      walletBalancePaise: (json['walletBalancePaise'] as num?)?.toInt(),
      remainingBalance: (json['remainingBalance'] as num?)?.toDouble(),
      remainingBalancePaise: (json['remainingBalancePaise'] as num?)?.toInt(),
      remainingAffordableMinutes: remMin,
      remainingAffordableSeconds: remSec,
      ratePerMinute: (json['ratePerMinute'] as num?)?.toDouble(),
      rateSnapshotPaise: (json['rateSnapshotPaise'] as num?)?.toInt(),
      warningLevel: (json['warningLevel'] ?? 'NORMAL').toString(),
      sessionStatus: json['sessionStatus']?.toString() ?? json['status']?.toString(),
      serverTimestamp: json['serverTimestamp']?.toString(),
      connectedAt: json['connectedAt']?.toString(),
      billingStartedAt: json['billingStartedAt']?.toString(),
    );
  }
}
