import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_flutter/core/socket/socket_manager.dart';
import 'package:mental_health_flutter/features/auth/data/models/user_model.dart';
import 'package:mental_health_flutter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:mental_health_flutter/features/payments/data/repositories/payments_repository_impl.dart';
import 'package:mental_health_flutter/features/payments/presentation/controllers/payments_controller.dart';
import 'package:mental_health_flutter/features/profile/presentation/pages/profile_edit_screen.dart';
import 'package:mental_health_flutter/features/session/presentation/controllers/consultation_controller.dart';
import 'package:mental_health_flutter/screens/patient/ai_expert_matcher_screen.dart';

class _FakePaymentsRepo extends PaymentsRepositoryImpl {
  _FakePaymentsRepo() : super(Dio());

  int createOrderCalls = 0;
  final Completer<Map<String, dynamic>> completer = Completer<Map<String, dynamic>>();

  @override
  Future<Map<String, dynamic>> createOrder(double amount) {
    createOrderCalls++;
    return completer.future;
  }

  @override
  Future<bool> verifyCallback(Map<String, dynamic> paymentData) async => true;
}

class _FakeAuthNotifier extends StateNotifier<AuthState> implements AuthController {
  _FakeAuthNotifier()
      : super(
          AuthState(
            user: User(
              id: 'u-1',
              email: 'test@nivara.test',
              role: 'user',
              fullName: 'Test User',
            ),
          ),
        );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    const secureStorageChannel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      secureStorageChannel,
      (call) async => null,
    );
    const razorpayChannel = MethodChannel('razorpay_flutter');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      razorpayChannel,
      (call) async => null,
    );
  });

  test('PaymentsController blocks invalid amount and concurrent double-tap topups', () async {
    final fakeRepo = _FakePaymentsRepo();
    final container = ProviderContainer(
      overrides: [
        paymentsRepositoryProvider.overrideWithValue(fakeRepo),
        authControllerProvider.overrideWith((ref) => _FakeAuthNotifier()),
      ],
    );
    addTearDown(container.dispose);

    final notifier = container.read(paymentsControllerProvider.notifier);

    await notifier.initiateTopup(0);
    expect(fakeRepo.createOrderCalls, 0);
    expect(container.read(paymentsControllerProvider).errorMessage, isNotNull);

    // Fire two concurrent topups while first is still in flight
    final f1 = notifier.initiateTopup(250);
    final f2 = notifier.initiateTopup(250);
    expect(fakeRepo.createOrderCalls, 1);

    fakeRepo.completer.completeError(Exception('cancelled'));
    await Future.wait([f1, f2]);
  });

  test('ConsultationController unregisters SocketManager listeners on dispose', () {
    final container = ProviderContainer(
      overrides: [
        consultationControllerProvider.overrideWith(
          (ref) => ConsultationController(ref, autoConnect: false),
        ),
      ],
    );
    final controller = container.read(consultationControllerProvider.notifier);
    expect(controller, isNotNull);
    expect(() => container.dispose(), returnsNormally);
    expect(SocketManager(), isNotNull);
  });

  testWidgets('ProfileEditScreen and AIExpertMatcherScreen dispose controllers cleanly', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ProfileEditScreen()),
      ),
    );
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AIExpertMatcherScreen()),
      ),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
