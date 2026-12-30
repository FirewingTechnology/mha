import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:mental_health_flutter/features/payments/data/repositories/payments_repository_impl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:mental_health_flutter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:mental_health_flutter/features/wallet/presentation/controllers/wallet_controller.dart';
import '../../../../core/errors/error_handler.dart';

class PaymentsState {
  final bool isProcessing;
  final String? errorMessage;

  PaymentsState({this.isProcessing = false, this.errorMessage});

  PaymentsState copyWith({bool? isProcessing, String? errorMessage, bool clearError = false}) {
    return PaymentsState(
      isProcessing: isProcessing ?? this.isProcessing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final paymentsControllerProvider = StateNotifierProvider<PaymentsController, PaymentsState>((ref) {
  return PaymentsController(ref);
});

class PaymentsController extends StateNotifier<PaymentsState> {
  final Ref _ref;
  Razorpay? _razorpay;

  PaymentsController(this._ref) : super(PaymentsState()) {
    if (!kIsWeb) {
      _razorpay = Razorpay();
      _razorpay?.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
      _razorpay?.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
      _razorpay?.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    }
  }

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  Future<void> initiateTopup(double amount) async {
    if (state.isProcessing) return;
    if (amount <= 0) {
      state = state.copyWith(errorMessage: "Please enter a valid recharge amount.");
      return;
    }
    final user = _ref.read(authControllerProvider).user;
    if (user == null) {
      state = state.copyWith(errorMessage: "Please sign in to add money.");
      return;
    }

    state = state.copyWith(isProcessing: true, clearError: true);
    try {
      final repo = _ref.read(paymentsRepositoryProvider);
      final orderData = await repo.createOrder(amount);
      final orderId = orderData['order_id'] ?? '';
      final keyId = orderData['key_id'] ?? 'rzp_test_YOUR_KEY_HERE';

      if (kIsWeb) {
        state = state.copyWith(
          isProcessing: false,
          errorMessage: "Online payment gateway is available on Android and iOS mobile app.",
        );
        return;
      }

      var options = {
        'key': keyId,
        'amount': orderData['amount'] ?? (amount * 100).round(),
        'name': 'Mental Health Marketplace',
        'description': 'Wallet Topup',
        'order_id': orderId,
        'prefill': {
          'contact': user.phoneNumber ?? '',
          'email': user.email,
        }
      };
      
      _razorpay?.open(options);
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: ErrorHandler.getUserFriendlyMessage(e),
      );
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      final repo = _ref.read(paymentsRepositoryProvider);
      // Wait for backend verify
      await repo.verifyCallback({
        'razorpay_payment_id': response.paymentId,
        'razorpay_order_id': response.orderId,
        'razorpay_signature': response.signature,
        'idempotency_key': 'rzp_${response.orderId ?? ''}_${response.paymentId ?? ''}',
      });

      // Fetch wallet balance to update UI after successful payment
      _ref.read(walletControllerProvider.notifier).fetchBalance();
      state = state.copyWith(isProcessing: false);
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Verification failed: ${ErrorHandler.getUserFriendlyMessage(e)}',
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    state = state.copyWith(
      isProcessing: false,
      errorMessage: 'Payment Failed: ${response.message ?? "Cancelled"}',
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    state = state.copyWith(
      isProcessing: false,
      errorMessage: 'External Wallet selected: ${response.walletName}',
    );
  }
}
