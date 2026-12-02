import 'package:dio/dio.dart';
import 'package:mental_health_flutter/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_client.dart';
import 'package:mental_health_flutter/features/notifications/data/repositories/notification_repository_impl.dart';

final notificationRepositoryProvider = Provider<NotificationRepositoryImpl>((ref) {
  final apiService = ref.watch(apiClientProvider);
  return NotificationRepositoryImpl(apiService.dio);
});

class NotificationRepositoryImpl {
  final Dio _dio;

  NotificationRepositoryImpl(this._dio);

  Future<void> registerDeviceToken(String token) async {
    await _dio.post(
      '/notifications/register-device',
      data: {'token': token},
    );
  }

  Future<void> unregisterDeviceToken(String token) async {
    await _dio.post(
      '/notifications/unregister-device',
      data: {'token': token},
    );
  }
}
