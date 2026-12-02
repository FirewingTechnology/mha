import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/features/wallet/presentation/controllers/wallet_controller.dart';
import 'package:mental_health_flutter/features/wallet/data/models/transaction_model.dart';

void main() {
  group('WalletController Tests', () {
    test('Initial wallet state has zero balance and empty transactions', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(walletControllerProvider);
      expect(state.balance, 0.0);
      expect(state.transactions, isEmpty);
      expect(state.isLoading, false);
      expect(state.errorMessage, isNull);
    });

    test('updateBalance updates state with authoritative new balance', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(walletControllerProvider.notifier);
      notifier.updateBalance(750.50);

      final state = container.read(walletControllerProvider);
      expect(state.balance, 750.50);
    });

    test('TransactionModel parses backend JSON correctly', () {
      final json = {
        'id': 'tx_123456',
        'amount': 250.0,
        'type': 'credit',
        'reason': 'Wallet recharge via Razorpay',
        'timestamp': '2026-08-20T12:00:00.000Z',
      };

      final tx = TransactionModel.fromJson(json);
      expect(tx.id, 'tx_123456');
      expect(tx.amount, 250.0);
      expect(tx.type, 'credit');
      expect(tx.reason, 'Wallet recharge via Razorpay');
    });
  });
}
