class TransactionModel {
  final String id;
  final String fromUserId;
  final String toUserId;
  final double amount;
  final String type; // 'credit' or 'debit'
  final String reason;
  final DateTime timestamp;

  TransactionModel({
    required this.id,
    this.fromUserId = '',
    this.toUserId = '',
    required this.amount,
    required this.type,
    required this.reason,
    required this.timestamp,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: (json['id'] ?? json['_id'] ?? json['transactionId'] ?? json['transaction_id'] ?? '').toString(),
      fromUserId: (json['fromUserId'] ?? json['from_user_id'] ?? '').toString(),
      toUserId: (json['toUserId'] ?? json['to_user_id'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      type: (json['type'] ?? 'credit').toString(),
      reason: (json['reason'] ?? 'Wallet transaction').toString(),
      timestamp: json['timestamp'] != null
          ? (DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}
