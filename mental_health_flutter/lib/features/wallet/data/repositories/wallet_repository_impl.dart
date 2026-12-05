import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/transaction_model.dart';

final walletRepositoryProvider = Provider<WalletRepositoryImpl>((ref) {
  return WalletRepositoryImpl(ApiClient().dio);
});

class WalletRepositoryImpl {
  final Dio _dio;

  WalletRepositoryImpl(this._dio);

  Future<double> getBalance(String userId, {String? secondaryId}) async {
    final query = userId.isNotEmpty ? {'user_id': userId} : null;
    try {
      final res = await _dio.get('/wallet/balance', queryParameters: query);
      final data = res.data is Map ? (res.data['data'] ?? res.data) : {};
      final balanceVal = data['balance'] ?? data['availableBalance'] ?? data['balance_inr'];
      if (balanceVal is num && balanceVal.toDouble() > 0) {
        return balanceVal.toDouble();
      }
    } catch (_) {}

    if (secondaryId != null && secondaryId.isNotEmpty && secondaryId != userId) {
      try {
        final res2 = await _dio.get('/wallet/balance', queryParameters: {'user_id': secondaryId});
        final data2 = res2.data is Map ? (res2.data['data'] ?? res2.data) : {};
        final balanceVal2 = data2['balance'] ?? data2['availableBalance'] ?? data2['balance_inr'];
        if (balanceVal2 is num && balanceVal2.toDouble() > 0) {
          return balanceVal2.toDouble();
        }
      } catch (_) {}
    }
    return 0.0;
  }

  Future<List<TransactionModel>> getTransactions(String userId, {String? secondaryId}) async {
    final query = userId.isNotEmpty ? {'user_id': userId} : null;
    try {
      final res = await _dio.get('/wallet/transaction_history', queryParameters: query);
      final data = res.data is Map ? (res.data['data'] ?? res.data) : {};
      final List<dynamic> txs = data['transactions'] ?? [];
      if (txs.isNotEmpty) {
        return txs.map((e) => TransactionModel.fromJson(e)).toList();
      }
    } catch (_) {}

    if (secondaryId != null && secondaryId.isNotEmpty && secondaryId != userId) {
      try {
        final res2 = await _dio.get('/wallet/transaction_history', queryParameters: {'user_id': secondaryId});
        final data2 = res2.data is Map ? (res2.data['data'] ?? res2.data) : {};
        final List<dynamic> txs2 = data2['transactions'] ?? [];
        if (txs2.isNotEmpty) {
          return txs2.map((e) => TransactionModel.fromJson(e)).toList();
        }
      } catch (_) {}
    }
    return [];
  }

  Future<Map<String, dynamic>> createTopUpOrder(double amountInr) async {
    final res = await _dio.post(
      '/payments/wallet/create-order',
      data: {'amount_inr': amountInr},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<bool> verifyTopUp({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    required double amountInr,
    String? idempotencyKey,
  }) async {
    final res = await _dio.post(
      '/payments/wallet/verify-callback',
      data: {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
        'amount_inr': amountInr,
        'idempotency_key': idempotencyKey ?? 'rzp_${razorpayOrderId}_${razorpayPaymentId}',
      },
    );
    return res.data['success'] == true;
  }
}
