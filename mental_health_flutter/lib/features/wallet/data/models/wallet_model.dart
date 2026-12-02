class WalletModel {
  final String id;
  final double balance;
  final String currency;

  WalletModel({required this.id, required this.balance, required this.currency});

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'] ?? '',
      balance: (json['balance'] ?? 0.0).toDouble(),
      currency: json['currency'] ?? 'USD',
    );
  }
}
