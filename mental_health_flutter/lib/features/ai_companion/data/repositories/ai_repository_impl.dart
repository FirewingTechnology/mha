import 'package:dio/dio.dart';
import 'package:mental_health_flutter/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/ai_model.dart';
import 'package:mental_health_flutter/features/ai_companion/data/repositories/ai_repository_impl.dart';
import 'package:mental_health_flutter/features/ai_companion/data/models/ai_model.dart';

final aiRepositoryProvider = Provider<AIRepositoryImpl>((ref) {
  final apiService = ref.watch(apiClientProvider);
  return AIRepositoryImpl(apiService.dio);
});

class AIRepositoryImpl {
  final Dio _dio;

  AIRepositoryImpl(this._dio);

  Future<AIModel> getRecommendation() async {
    final res = await _dio.get('/ai/home_feed');
    return AIModel.fromJson(res.data['data'] ?? res.data);
  }

  Future<void> submitIntake(Map<String, dynamic> data) async {
    await _dio.post('/ai/intake', data: data);
  }
}
