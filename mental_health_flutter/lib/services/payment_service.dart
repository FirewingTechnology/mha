import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../models/payment_model.dart';
import '../utils/logger.dart';
import 'api_service.dart';

class PaymentService {
  final ApiService _apiService = ApiService();
  Razorpay? _razorpay;
  
  // Callbacks
  Function(PaymentSuccessResponse)? onPaymentSuccess;
  Function(PaymentFailureResponse)? onPaymentFailure;
  Function(ExternalWalletResponse)? onExternalWallet;
  
  PaymentService() {
    if (!kIsWeb) {
      _razorpay = Razorpay();
      _razorpay?.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
      _razorpay?.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentFailure);
      _razorpay?.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    }
  }
  
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    onPaymentSuccess?.call(response);
  }
  
  void _handlePaymentFailure(PaymentFailureResponse response) {
    onPaymentFailure?.call(response);
  }
  
  void _handleExternalWallet(ExternalWalletResponse response) {
    onExternalWallet?.call(response);
  }
  
  // Create payment order
  Future<Map<String, dynamic>?> createPaymentOrder({
    required double amount,
    required String currency,
    String? appointmentId,
    String? description,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.createPaymentEndpoint,
        data: {
          'amount': amount,
          'currency': currency,
          if (appointmentId != null) 'appointment_id': appointmentId,
          if (description != null) 'description': description,
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      Logger.error('Error creating payment order', 'PaymentService', e);
      rethrow;
    }
  }
  
  // Open Razorpay checkout
  void openCheckout({
    required String orderId,
    required double amount,
    required String name,
    required String email,
    required String phone,
    String? description,
  }) {
    final options = {
      'key': 'rzp_test_1DP5mmOlF5G5ag', // Replace with your Razorpay key
      'amount': (amount * 100).toInt(), // Amount in paise
      'currency': 'INR',
      'name': 'Mental Health App',
      'description': description ?? 'Payment for appointment',
      'order_id': orderId,
      'prefill': {
        'contact': phone,
        'email': email,
      },
      'external': {
        'wallets': ['paytm']
      }
    };
    
    try {
      if (kIsWeb) {
        Logger.error('Razorpay is not supported on Web in this setup', 'PaymentService', null);
        // You could mock success or show an alert here
        return;
      }
      _razorpay?.open(options);
    } catch (e) {
      Logger.error('Error opening Razorpay checkout', 'PaymentService', e);
    }
  }
  
  // Verify payment
  Future<bool> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.verifyPaymentEndpoint,
        data: {
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
      );
      
      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error verifying payment', 'PaymentService', e);
      return false;
    }
  }
  
  // Get payment history
  Future<List<Payment>> getPaymentHistory({int page = 1, int limit = 20}) async {
    try {
      final response = await _apiService.get(
        AppConfig.getPaymentHistoryEndpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map 
            ? response.data['payments'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Payment.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting payment history', 'PaymentService', e);
      rethrow;
    }
  }
  
  // Get wallet balance
  Future<Wallet?> getWallet() async {
    try {
      // The backend requires user_id as query parameter
      final response = await _apiService.get(
        AppConfig.getWalletEndpoint,
        queryParameters: {},
      );
      
      if (response.statusCode == 200) {
        // Backend returns {userId, balance}
        final data = response.data;
        final wallet = Wallet(
          userId: data['userId'] ?? '',
          balance: (data['balance'] ?? 0.0).toDouble(),
        );
        return wallet;
      }
      
      return null;
    } catch (e) {
      Logger.error('Error getting wallet', 'PaymentService', e);
      return null; // Return null instead of rethrowing to handle 404
    }
  }
  
  // Add money to wallet
  Future<bool> addMoneyToWallet(double amount) async {
    try {
      final response = await _apiService.post(
        AppConfig.addMoneyEndpoint,
        data: {'amount': amount},
      );
      
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      Logger.error('Error adding money to wallet', 'PaymentService', e);
      return false; // Return false instead of rethrowing
    }
  }
  
  // Withdraw money from wallet
  Future<bool> withdrawMoneyFromWallet(double amount) async {
    try {
      final response = await _apiService.post(
        AppConfig.withdrawMoneyEndpoint,
        data: {'amount': amount},
      );
      
      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error withdrawing money from wallet', 'PaymentService', e);
      return false; // Return false instead of rethrowing
    }
  }
  
  // Dispose
  void dispose() {
    _razorpay?.clear();
  }
}
