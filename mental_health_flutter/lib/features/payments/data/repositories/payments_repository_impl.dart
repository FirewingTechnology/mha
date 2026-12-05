import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';

final paymentsRepositoryProvider = Provider<PaymentsRepositoryImpl>((ref) {
  return PaymentsRepositoryImpl(ApiClient().dio);
});

class PaymentsRepositoryImpl {
  final Dio _dio;

  PaymentsRepositoryImpl(this._dio);

  Future<Map<String, dynamic>> createOrder(double amount) async {
    final res = await _dio.post(
      '/payments/wallet/create-order',
      data: {'amount_inr': amount},
    );
    final data = res.data is Map ? (res.data['data'] ?? res.data) : {};
    return Map<String, dynamic>.from(data as Map);
  }

  Future<bool> verifyCallback(Map<String, dynamic> paymentData) async {
    final payload = Map<String, dynamic>.from(paymentData);
    payload.putIfAbsent(
      'idempotency_key',
      () => 'rzp_${payload['razorpay_order_id'] ?? ''}_${payload['razorpay_payment_id'] ?? ''}',
    );
    final res = await _dio.post(
      '/payments/wallet/verify-callback',
      data: payload,
    );
    return res.statusCode == 200 || (res.data is Map && res.data['success'] == true);
  }
}
