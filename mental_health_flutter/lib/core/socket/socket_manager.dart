import 'package:socket_io_client/socket_io_client.dart' as io_client;
import '../../config/app_config.dart';
import '../storage/secure_storage.dart';
import 'package:flutter/foundation.dart';

class SocketManager {
  static final SocketManager _instance = SocketManager._internal();
  io_client.Socket? socket;
  final SecureStorage _storage = SecureStorage();
  final Map<String, List<Function(dynamic)>> _listeners = {};

  final Set<String> _joinedRooms = {};

  factory SocketManager() {
    return _instance;
  }

  SocketManager._internal();

  Future<void> connect() async {
    final token = await _storage.getAccessToken();

    final Map<String, dynamic> authData = {};
    if (token != null && token.isNotEmpty) {
      authData['token'] = token;
      authData['authorization'] = 'Bearer $token';
    }

    if (socket != null && socket!.connected) {
      if (authData.isNotEmpty) {
        socket!.io.options?['auth'] = authData;
        socket!.io.options?['query'] = authData;
        socket!.auth = authData;
      }
      return;
    }

    if (socket == null) {
      final optionBuilder = io_client.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableAutoConnect()
          .enableReconnection();

      if (authData.isNotEmpty) {
        optionBuilder.setAuth(authData);
        optionBuilder.setQuery(authData);
      }

      socket = io_client.io(
        AppConfig.socketUrl,
        optionBuilder.build(),
      );

      socket?.onConnect((_) {
        debugPrint('Socket connected: ${socket?.id}');
        _rebindListeners();
      });

      socket?.onDisconnect((_) {
        debugPrint('Socket disconnected');
      });

      socket?.onConnectError((error) {
        if (error != null && error.toString().contains('websocket error')) {
          debugPrint('Socket info: WebSocket transport negotiating HTTP fallback.');
        } else {
          debugPrint('Socket connect error: $error');
        }
      });

      socket?.on('error', (data) {
        debugPrint('Socket error event: $data');
      });
    } else if (authData.isNotEmpty) {
      socket!.io.options?['auth'] = authData;
      socket!.io.options?['query'] = authData;
      socket!.auth = authData;
    }

    if (!socket!.connected) {
      socket!.connect();
    }
  }

  void _rebindListeners() {
    if (socket == null) return;
    _listeners.forEach((event, callbacks) {
      socket!.off(event);
      socket!.on(event, (data) {
        final cbs = List<Function(dynamic)>.from(_listeners[event] ?? []);
        for (final cb in cbs) {
          try {
            cb(data);
          } catch (e) {
            debugPrint('[SOCKET LISTENER ERROR] event=$event error=$e');
          }
        }
      });
    });
    for (final room in _joinedRooms) {
      if (room.startsWith('consultation:')) {
        final sessId = room.replaceFirst('consultation:', '');
        socket!.emit('join_consultation', {'sessionId': sessId});
      }
      socket!.emit('join_room', {'roomId': room, 'room_id': room});
      socket!.emit('join', {'roomId': room, 'room_id': room, 'room': room});
    }
  }

  void joinConsultation(String sessionId) {
    if (sessionId.isEmpty) return;
    final cleanId = sessionId.replaceFirst('consultation:', '');
    final consultationRoom = 'consultation:$cleanId';
    _joinedRooms.add(consultationRoom);
    _joinedRooms.add(cleanId);
    
    emit('join_consultation', {'sessionId': cleanId});
    emit('join_room', {'roomId': consultationRoom, 'room_id': consultationRoom});
    emit('join_room', {'roomId': cleanId, 'room_id': cleanId});
  }

  void joinRoom(String roomId) {
    if (roomId.isEmpty) return;
    _joinedRooms.add(roomId);
    if (!roomId.startsWith('consultation:')) {
      _joinedRooms.add('consultation:$roomId');
      emit('join_consultation', {'sessionId': roomId});
    }
    emit('join_room', {'roomId': roomId, 'room_id': roomId});
    emit('join', {'roomId': roomId, 'room_id': roomId, 'room': roomId});
  }

  void disconnect() {
    socket?.disconnect();
    socket?.dispose();
    socket = null;
  }

  // Subscribe to a specific event
  void on(String event, Function(dynamic) callback, {bool autoConnect = true}) {
    _listeners.putIfAbsent(event, () => []);
    if (!_listeners[event]!.contains(callback)) {
      _listeners[event]!.add(callback);
    }
    if (socket != null) {
      socket!.off(event);
      socket!.on(event, (data) {
        final cbs = List<Function(dynamic)>.from(_listeners[event] ?? []);
        for (final cb in cbs) {
          try {
            cb(data);
          } catch (e) {
            debugPrint('[SOCKET LISTENER ERROR] event=$event error=$e');
          }
        }
      });
    }
    if (autoConnect) {
      connect();
    }
  }

  // Unsubscribe
  void off(String event, [Function(dynamic)? callback]) {
    if (callback != null) {
      _listeners[event]?.remove(callback);
      if (_listeners[event]?.isEmpty ?? true) {
        _listeners.remove(event);
        socket?.off(event);
      }
    } else {
      _listeners.remove(event);
      socket?.off(event);
    }
  }

  // Emit an event
  void emit(String event, [dynamic data]) {
    if (socket == null || !socket!.connected) {
      connect().then((_) {
        socket?.emit(event, data);
      });
    } else {
      socket?.emit(event, data);
    }
  }
}
