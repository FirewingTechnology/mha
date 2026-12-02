import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/services/api_service.dart';
import '../models/session_model.dart';

final sessionRepositoryProvider = Provider<SessionRepositoryImpl>((ref) {
  final apiService = ref.watch(apiClientProvider);
  return SessionRepositoryImpl(apiService.dio);
});

class SessionRepositoryImpl {
  final Dio _dio;

  SessionRepositoryImpl(this._dio);

  Future<SessionModel> startSession({
    required String expertId,
    required String sessionType,
    required double ratePerMinute,
    required String expertRole,
    required String patientId,
    required String userId,
  }) async {
    const String url = '/live_sessions/start';

    try {
      final res = await _dio.post(
        url,
        data: {
          'expertId': expertId,
          'sessionType': sessionType,
          'ratePerMinute': ratePerMinute,
          'expertRole': expertRole,
        },
      );
      // Add missing required fields from the request that backend doesn't return
      final responseData = Map<String, dynamic>.from(res.data as Map);
      responseData['expertId'] = expertId;
      responseData['sessionType'] = sessionType;
      responseData['ratePerMinute'] = ratePerMinute;
      return SessionModel.fromJson(responseData);
    } on DioException catch (e) {
      final String serverMessage = (e.response?.data as Map?)?['detail']?.toString() ??
          (e.response?.data as Map?)?['message']?.toString() ??
          '';

      // If backend says "already in an active session", try to fetch and resume it
      if (e.response?.statusCode == 400) {
        if (serverMessage.toLowerCase().contains('already in an active session') ||
            serverMessage.toLowerCase().contains('active session')) {
          try {
            return await getActiveSession();
          } on DioException catch (resumeErr) {
            if (resumeErr.response?.statusCode == 404) {
              // No active session found to resume (or /my-session returned 404).
              // Attempt to clear any stale session locks on the server and retry start ONCE.
              final cleared = await clearStaleSessions();
              if (cleared) {
                try {
                  final retryRes = await _dio.post(
                    url,
                    data: {
                      'expertId': expertId,
                      'sessionType': sessionType,
                      'ratePerMinute': ratePerMinute,
                      'expertRole': expertRole,
                    },
                  );
                  final retryData = Map<String, dynamic>.from(retryRes.data as Map);
                  retryData['expertId'] = expertId;
                  retryData['sessionType'] = sessionType;
                  retryData['ratePerMinute'] = ratePerMinute;
                  return SessionModel.fromJson(retryData);
                } catch (_) {
                  // Fall through
                }
              }
              throw Exception(
                'A previous consultation is still active or pending cleanup on the server.\n'
                'Please wait 15 seconds, or restart your app to try again.',
              );
            }
          }
        }
      }

      if (serverMessage.isNotEmpty) {
        throw Exception(serverMessage);
      }
      throw Exception(e.message ?? 'Failed to start session. Please try again.');
    }
  }

  /// Fetches the current user's active session from the backend (used to resume after a crash or reconnect).
  Future<SessionModel> getActiveSession() async {
    final res = await _dio.get('/live_sessions/my-session');
    final data = Map<String, dynamic>.from(res.data as Map);
    return SessionModel.fromJson(data);
  }

  /// Force-end an existing active session (used to clear stale sessions before starting new ones).
  Future<void> forceEndSession(String sessionId) async {
    try {
      await _dio.post('/live_sessions/$sessionId/end');
    } catch (_) {
      // Best-effort — ignore errors so the user can proceed
    }
  }

  /// Clears any stuck/stale active or initiated sessions for the current user on the backend.
  Future<bool> clearStaleSessions() async {
    try {
      final res = await _dio.post('/live_sessions/clear_stale');
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<void> setExpertStatus(String status) async {
    String url = '/live_sessions/set_status';

    await _dio.post(url, data: {'status': status});
  }
}
