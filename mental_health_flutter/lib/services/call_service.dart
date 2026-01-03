import '../config/app_config.dart';
import '../models/payment_model.dart';
import '../utils/logger.dart';
import 'api_service.dart';

class CallService {
  final ApiService _apiService = ApiService();
  
  // Initiate call
  Future<Map<String, dynamic>?> initiateCall({
    required String receiverId,
    String? appointmentId,
    String callType = 'video',
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.initiateCallEndpoint,
        data: {
          'receiver_id': receiverId,
          if (appointmentId != null) 'appointment_id': appointmentId,
          'call_type': callType,
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      }
      
      return null;
    } catch (e) {
      Logger.error('Error initiating call', 'CallService', e);
      rethrow;
    }
  }
  
  // End call
  Future<bool> endCall(String callId, int duration) async {
    try {
      final response = await _apiService.put(
        '${AppConfig.endCallEndpoint}/$callId',
        data: {
          'status': 'completed',
          'duration': duration,
        },
      );
      
      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error ending call', 'CallService', e);
      rethrow;
    }
  }
  
  // Get call history
  Future<List<Call>> getCallHistory({int page = 1, int limit = 20}) async {
    try {
      final response = await _apiService.get(
        AppConfig.getCallHistoryEndpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map 
            ? response.data['calls'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Call.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting call history', 'CallService', e);
      rethrow;
    }
  }
}
