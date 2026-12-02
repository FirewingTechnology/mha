import 'package:flutter_test/flutter_test.dart';
import 'package:mental_health_flutter/features/session/data/models/consultation_models.dart';

void main() {
  group('Consultation Models Unit Tests', () {
    test('ConsultationRequestModel parses valid backend JSON correctly', () {
      final json = {
        'requestId': 'req_123',
        'userId': 'user_abc',
        'expertId': 'exp_xyz',
        'expertRole': 'psychiatrist',
        'sessionType': 'chat',
        'ratePerMinute': 25.0,
        'status': 'PENDING',
        'createdAt': '2026-08-20T10:00:00.000Z',
        'expertName': 'Dr. Sharma',
        'expertPhoto': 'https://example.com/photo.jpg',
      };

      final model = ConsultationRequestModel.fromJson(json);

      expect(model.requestId, 'req_123');
      expect(model.userId, 'user_abc');
      expect(model.expertId, 'exp_xyz');
      expect(model.expertRole, 'psychiatrist');
      expect(model.mode, ConsultationMode.chat);
      expect(model.ratePerMinute, 25.0);
      expect(model.status, 'PENDING');
      expect(model.expertName, 'Dr. Sharma');
      expect(model.expertPhoto, 'https://example.com/photo.jpg');
    });

    test('ConsultationSessionModel parses active session JSON correctly', () {
      final json = {
        'sessionId': 'sess_999',
        'userId': 'user_abc',
        'expertId': 'exp_xyz',
        'expertName': 'Dr. Sharma',
        'expertRole': 'Psychiatrist',
        'mode': 'voice',
        'status': 'active',
        'ratePerMinute': 30.0,
        'rateSnapshotPaise': 3000,
        'platformCommissionPercent': 15,
        'durationSeconds': 120,
        'billableMinutes': 2,
        'totalAmount': 60.0,
        'professionalAmount': 51.0,
        'platformCommission': 9.0,
        'reconciliationStatus': 'MATCHED',
      };

      final session = ConsultationSessionModel.fromJson(json);

      expect(session.sessionId, 'sess_999');
      expect(session.mode, ConsultationMode.voice);
      expect(session.status, ConsultationStatus.active);
      expect(session.ratePerMinute, 30.0);
      expect(session.durationMinutes, 2);
      expect(session.totalAmount, 60.0);
      expect(session.professionalAmount, 51.0);
      expect(session.platformCommission, 9.0);
      expect(session.reconciliationStatus, 'MATCHED');
    });

    test('ConsultationTickModel parses server tick correctly', () {
      final json = {
        'sessionId': 'sess_999',
        'elapsedSeconds': 125,
        'billableMinutes': 3,
        'accruedCost': 90.0,
        'availableBalance': 210.0,
        'remainingAffordableMinutes': 7,
        'warningLevel': 'NORMAL',
      };

      final tick = ConsultationTickModel.fromJson(json);

      expect(tick.sessionId, 'sess_999');
      expect(tick.elapsedSeconds, 125);
      expect(tick.billableMinutes, 3);
      expect(tick.accruedCost, 90.0);
      expect(tick.availableBalance, 210.0);
      expect(tick.remainingAffordableMinutes, 7);
      expect(tick.warningLevel, 'NORMAL');
    });

    test('ConsultationReceiptModel parses final settlement receipt correctly', () {
      final json = {
        'sessionId': 'sess_999',
        'durationMinutes': 5,
        'durationSeconds': 300,
        'totalAmount': 150.0,
        'professionalAmount': 127.5,
        'platformCommission': 22.5,
        'transactionId': 'TX_1724150000',
        'newBalance': 350.0,
        'reconciliationStatus': 'MATCHED',
        'terminationReason': 'User ended consultation',
        'mode': 'chat',
        'ratePerMinute': 30.0,
        'expertName': 'Dr. Sharma',
        'expertRole': 'Psychiatrist',
      };

      final receipt = ConsultationReceiptModel.fromJson(json);

      expect(receipt.sessionId, 'sess_999');
      expect(receipt.durationMinutes, 5);
      expect(receipt.grossAmount, 150.0);
      expect(receipt.professionalAmount, 127.5);
      expect(receipt.platformCommission, 22.5);
      expect(receipt.transactionId, 'TX_1724150000');
      expect(receipt.newBalance, 350.0);
      expect(receipt.reconciliationStatus, 'MATCHED');
      expect(receipt.terminationReason, 'User ended consultation');
    });
  });
}
