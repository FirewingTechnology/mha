import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/features/notifications/data/repositories/notification_repository_impl.dart';

class NotificationState {
  final List<dynamic> notifications;

  NotificationState({
    this.notifications = const [],
  });

  NotificationState copyWith({
    List<dynamic>? notifications,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
    );
  }
}

final notificationControllerProvider = StateNotifierProvider<NotificationController, NotificationState>((ref) {
  return NotificationController(ref);
});

class NotificationController extends StateNotifier<NotificationState> {
  final Ref _ref;

  NotificationController(this._ref) : super(NotificationState());

  Future<void> registerDeviceToken(String token) async {
    try {
      final repo = _ref.read(notificationRepositoryProvider);
      await repo.registerDeviceToken(token);
    } catch (e) {
      // Silently fail or log
    }
  }

  Future<void> unregisterDeviceToken(String token) async {
    try {
      final repo = _ref.read(notificationRepositoryProvider);
      await repo.unregisterDeviceToken(token);
    } catch (e) {
      // Silently fail or log
    }
  }

  void addNotification(dynamic notification) {
    state = state.copyWith(notifications: [notification, ...state.notifications]);
  }
}
