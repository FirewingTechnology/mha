import 'package:dio/dio.dart';
import 'package:mental_health_flutter/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';

final chatRepositoryProvider = Provider<ChatRepositoryImpl>((ref) {
  final apiService = ref.watch(apiClientProvider);
  return ChatRepositoryImpl(apiService.dio);
});

class ChatRepositoryImpl {
  final Dio _dio;

  ChatRepositoryImpl(this._dio);

  Future<List<ChatRoomModel>> getChatRooms() async {
    try {
      final res = await _dio.get('/chat/rooms');
      final List<dynamic> data = res.data['data'] ?? [];
      return data.map((e) => ChatRoomModel.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<ChatMessageModel>> fetchMessageHistory(String sessionId, {int page = 1, int limit = 100}) async {
    try {
      final res = await _dio.get(
        '/chat/history',
        queryParameters: {'sessionId': sessionId, 'page': page, 'limit': limit},
      );
      final List<dynamic> data = res.data['messages'] ?? res.data['data'] ?? [];
      return data.map((e) => ChatMessageModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }
}
