import '../config/app_config.dart';
import '../models/payment_model.dart';
import '../utils/logger.dart';
import 'api_service.dart';

class ReviewService {
  final ApiService _apiService = ApiService();
  
  // Get reviews for doctor/counselor
  Future<List<Review>> getReviews({
    String? doctorId,
    String? counselorId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      
      if (doctorId != null) queryParams['doctor_id'] = doctorId;
      if (counselorId != null) queryParams['counselor_id'] = counselorId;
      
      final response = await _apiService.get(
        AppConfig.getReviewsEndpoint,
        queryParameters: queryParams,
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map 
            ? response.data['reviews'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Review.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting reviews', 'ReviewService', e);
      rethrow;
    }
  }
  
  // Create review
  Future<Review?> createReview({
    required String patientId,
    String? doctorId,
    String? counselorId,
    String? appointmentId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.createReviewEndpoint,
        data: {
          'patient_id': patientId,
          if (doctorId != null) 'doctor_id': doctorId,
          if (counselorId != null) 'counselor_id': counselorId,
          if (appointmentId != null) 'appointment_id': appointmentId,
          'rating': rating,
          if (comment != null) 'comment': comment,
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Review.fromJson(response.data);
      }
      
      return null;
    } catch (e) {
      Logger.error('Error creating review', 'ReviewService', e);
      rethrow;
    }
  }
}
