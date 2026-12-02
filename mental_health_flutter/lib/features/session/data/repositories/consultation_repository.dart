import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/error_handler.dart';
import '../../../../core/network/api_client.dart';
import '../models/consultation_models.dart';

final consultationRepositoryProvider = Provider<ConsultationRepository>((ref) {
  return ConsultationRepository(ApiClient().dio);
});

class ConsultationRepository {
  final Dio _dio;

  ConsultationRepository(this._dio);

  /// Requests a consultation with a professional (without premature money deduction).
  Future<ConsultationRequestModel> requestConsultation({
    required String expertId,
    required String expertRole,
    required ConsultationMode mode,
    String? problemDescription,
  }) async {
    final modeStr = mode == ConsultationMode.voice ? 'call' : (mode == ConsultationMode.video ? 'video' : 'chat');
    
    try {
      final res = await _dio.post(
        '/live_sessions/request',
        data: {
          'expertId': expertId,
          'expertRole': expertRole,
          'sessionType': modeStr,
          'problemDescription': problemDescription,
        },
      );

      final data = Map<String, dynamic>.from(res.data as Map);
      return ConsultationRequestModel.fromJson(data);
    } on DioException catch (e) {
      final resData = e.response?.data;
      if (resData is Map) {
        final detail = resData['detail'];
        if (detail is Map) {
          final code = detail['code']?.toString();
          final msg = detail['message']?.toString();
          if (code == 'INSUFFICIENT_BALANCE') {
            final required = detail['required'];
            final available = detail['available'];
            throw Exception('Insufficient wallet balance (₹$available). Minimum ₹$required required to start.');
          }
          if (msg != null) throw Exception(msg);
        }
      }
      throw Exception(ErrorHandler.getUserFriendlyMessage(e));
    }
  }

  /// Cancels an in-flight consultation request.
  Future<bool> cancelRequest(String requestId) async {
    try {
      final res = await _dio.post(
        '/live_sessions/cancel',
        data: {'requestId': requestId},
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Checks status of an in-flight consultation request.
  Future<Map<String, dynamic>?> checkRequestStatus(String requestId) async {
    try {
      final res = await _dio.get('/live_sessions/request_status/$requestId');
      if (res.statusCode == 200 && res.data is Map) {
        return Map<String, dynamic>.from(res.data as Map);
      }
    } catch (_) {}
    return null;
  }

  /// Marks the communication stream connected and officially establishes billingStartedAt on backend.
  Future<ConsultationSessionModel> markConnected(String sessionId) async {
    try {
      final res = await _dio.post(
        '/live_sessions/connected',
        data: {'sessionId': sessionId},
      );
      final data = Map<String, dynamic>.from(res.data as Map);
      return ConsultationSessionModel.fromJson(data);
    } on DioException catch (e) {
      final msg = (e.response?.data as Map?)?['detail']?.toString();
      throw Exception(msg ?? e.message ?? 'Failed to confirm connection.');
    }
  }

  /// Server-authoritative heartbeat and per-minute spending ticker.
  Future<ConsultationTickModel> pingSession(String sessionId) async {
    final res = await _dio.post(
      '/live_sessions/ping',
      data: {'sessionId': sessionId},
    );
    final data = Map<String, dynamic>.from(res.data as Map);
    return ConsultationTickModel.fromJson(data);
  }

  /// Finalizes the consultation session, records immutable ledger debit, and computes authoritative receipt.
  Future<ConsultationReceiptModel> endSession({
    required String sessionId,
    String reason = 'User ended consultation',
  }) async {
    final res = await _dio.post(
      '/live_sessions/end',
      data: {
        'sessionId': sessionId,
        'reason': reason,
      },
    );
    final data = Map<String, dynamic>.from(res.data as Map);
    return ConsultationReceiptModel.fromJson(data);
  }

  /// Fetches the user's authoritative active session to recover state on reconnect or app resume.
  Future<ConsultationSessionModel?> getMyActiveSession() async {
    try {
      final res = await _dio.get('/live_sessions/my-session');
      if (res.data != null && res.data is Map) {
        final data = Map<String, dynamic>.from(res.data as Map);
        if (data.isNotEmpty && data['sessionId'] != null) {
          return ConsultationSessionModel.fromJson(data);
        }
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Retrieves final reconciliation receipt for verification.
  Future<ConsultationReceiptModel?> getReconciliation(String sessionId) async {
    try {
      final res = await _dio.get('/live_sessions/reconciliation/$sessionId');
      if (res.data != null && res.data is Map) {
        final data = Map<String, dynamic>.from(res.data as Map);
        return ConsultationReceiptModel.fromJson(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
