import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/features/wallet/data/repositories/wallet_repository_impl.dart';
import '../../../../core/socket/socket_manager.dart';
import '../../../../core/errors/error_handler.dart';
import 'package:mental_health_flutter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:mental_health_flutter/features/auth/data/models/user_model.dart';
import 'package:mental_health_flutter/features/wallet/data/models/transaction_model.dart';

class WalletState {
  final double balance;
  final List<TransactionModel> transactions;
  final bool isLoading;
  final bool isLoaded;
  final String? errorMessage;

  WalletState({
    this.balance = 0.0,
    this.transactions = const [],
    this.isLoading = false,
    this.isLoaded = false,
    this.errorMessage,
  });

  WalletState copyWith({
    double? balance,
    List<TransactionModel>? transactions,
    bool? isLoading,
    bool? isLoaded,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final walletControllerProvider = StateNotifierProvider<WalletController, WalletState>((ref) {
  return WalletController(ref);
});

class WalletController extends StateNotifier<WalletState> {
  final Ref _ref;

  WalletController(this._ref) : super(WalletState()) {
    _initSocketListeners();
  }

  void _initSocketListeners() {
    final socketManager = SocketManager();

    void handleBalanceUpdate(dynamic data) {
      if (data is Map) {
        final newBalance = (data['newBalance'] as num?)?.toDouble() ?? (data['balance'] as num?)?.toDouble();
        if (newBalance != null) {
          state = state.copyWith(balance: newBalance, isLoaded: true);
        }
        fetchTransactions();
      }
    }

    socketManager.on('wallet_recharged', handleBalanceUpdate, autoConnect: false);
    socketManager.on('balance_deducted', handleBalanceUpdate, autoConnect: false);
    socketManager.on('wallet.updated', handleBalanceUpdate, autoConnect: false);
    socketManager.on('wallet_updated', handleBalanceUpdate, autoConnect: false);
    socketManager.on('professional_wallet_updated', handleBalanceUpdate, autoConnect: false);
    socketManager.on('chat_message_charged', handleBalanceUpdate, autoConnect: false);
    socketManager.on('consultation_ended', (_) => fetchAll(), autoConnect: false);
    socketManager.on('connect', (_) => fetchAll(), autoConnect: false);
  }

  void updateBalance(double newBalance) {
    state = state.copyWith(balance: newBalance, isLoaded: true);
  }

  String _getPrimaryId(User user) {
    if (user.patientId != null && user.patientId!.isNotEmpty) return user.patientId!;
    if (user.psychiatristId != null && user.psychiatristId!.isNotEmpty) return user.psychiatristId!;
    if (user.counselorId != null && user.counselorId!.isNotEmpty) return user.counselorId!;
    return user.id ?? '';
  }

  String _getSecondaryId(User user) {
    return user.id ?? user.patientId ?? '';
  }

  Future<void> fetchBalance() async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) return;
    
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(walletRepositoryProvider);
      final primaryId = _getPrimaryId(user);
      final secondaryId = _getSecondaryId(user);
      final balance = await repo.getBalance(primaryId, secondaryId: secondaryId);
      state = state.copyWith(balance: balance, isLoading: false, isLoaded: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ErrorHandler.getUserFriendlyMessage(e),
      );
    }
  }

  Future<void> fetchTransactions() async {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) return;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(walletRepositoryProvider);
      final primaryId = _getPrimaryId(user);
      final secondaryId = _getSecondaryId(user);
      final txs = await repo.getTransactions(primaryId, secondaryId: secondaryId);
      state = state.copyWith(transactions: txs, isLoading: false, isLoaded: true);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ErrorHandler.getUserFriendlyMessage(e),
      );
    }
  }

  Future<Map<String, dynamic>?> createTopUpOrder(double amountInr) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(walletRepositoryProvider);
      final orderData = await repo.createTopUpOrder(amountInr);
      state = state.copyWith(isLoading: false);
      return orderData;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: ErrorHandler.getUserFriendlyMessage(e));
      return null;
    }
  }

  Future<bool> verifyTopUp({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    required double amountInr,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(walletRepositoryProvider);
      final success = await repo.verifyTopUp(
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
        amountInr: amountInr,
      );
      if (success) {
        await fetchAll();
      }
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: ErrorHandler.getUserFriendlyMessage(e));
      return false;
    }
  }

  Future<void> fetchAll() async {
    await Future.wait([
      fetchBalance(),
      fetchTransactions(),
    ]);
  }
}
