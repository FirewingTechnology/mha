import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import '../models/expert_model.dart';

final discoverRepositoryProvider = Provider<DiscoverRepositoryImpl>((ref) {
  return DiscoverRepositoryImpl(ApiClient().dio);
});

class DiscoverRepositoryImpl {
  final Dio _dio;

  DiscoverRepositoryImpl(this._dio);

  Future<List<ExpertModel>> discoverExperts({
    String? role,
    String? liveStatus,
    String sortBy = 'rating',
    int skip = 0,
    int limit = 20,
  }) async {
    try {
      final res = await _dio.get(
        '/professionals/discover',
        queryParameters: {
          if (role != null && role.isNotEmpty) 'role': role,
          if (liveStatus != null && liveStatus.isNotEmpty) 'live_status': liveStatus,
          'sort_by': sortBy,
          'skip': skip,
          'limit': limit,
        },
      );
      final List<dynamic> data = res.data['data'] ?? [];
      return data.map((e) => ExpertModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (e) {
      debugPrint('Error in discoverExperts: $e');
      return [];
    }
  }
}
