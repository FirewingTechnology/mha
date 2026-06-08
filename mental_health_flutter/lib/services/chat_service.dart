import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';
import '../models/chat_model.dart';
import '../utils/logger.dart';
import 'api_service.dart';

class ChatService {
  final ApiService _apiService = ApiService();
  io.Socket? _socket;
  Timer? _heartbeatTimer;
  
  // Callbacks
  Function(ChatMessage)? onMessageReceived;
  Function(String roomId, bool isTyping)? onTypingStatus;
  Function(ChatMessage)? onMessageRead;
  Function()? onConnected;
  Function()? onDisconnected;
  Function(String)? onError;
  
  // Connect to socket
  Future<void> connect(String userId) async {
    try {
      final token = await _apiService.getAccessToken();
      
      _socket = io.io(
        AppConfig.socketUrl,
        io.OptionBuilder()
            .setTransports(['websocket'])
            .enableAutoConnect()
            .setAuth({'token': token})
            .setQuery({'userId': userId})
            .build(),
      );
      
      _socket?.onConnect((_) {
        Logger.info('Socket connected', 'ChatService');
        onConnected?.call();
      });
      
      _socket?.onDisconnect((_) {
        Logger.info('Socket disconnected', 'ChatService');
        onDisconnected?.call();
      });
      
      _socket?.onError((error) {
        Logger.error('Socket error: $error', 'ChatService');
        onError?.call(error.toString());
      });
      
      // Listen for new messages
      _socket?.on('new_message', (data) {
        final message = ChatMessage.fromJson(data);
        onMessageReceived?.call(message);
      });
      
      // Listen for typing status
      _socket?.on('typing', (data) {
        final roomId = data['room_id'];
        final isTyping = data['is_typing'] ?? false;
        onTypingStatus?.call(roomId, isTyping);
      });
      
      // Listen for message read
      _socket?.on('message_read', (data) {
        final message = ChatMessage.fromJson(data);
        onMessageRead?.call(message);
      });
      
      _socket?.connect();
    } catch (e) {
      Logger.error('Error connecting to socket', 'ChatService', e);
      onError?.call(e.toString());
    }
  }
  
  // Disconnect socket
  void disconnect() {
    stopCallHeartbeat();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
  
  // Start Call Heartbeat
  void startCallHeartbeat(String callId, String userId) {
    stopCallHeartbeat(); // Ensure no duplicate timers
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _socket?.emit('call_heartbeat', {
        'callId': callId,
        'userId': userId,
      });
    });
  }
  
  // Stop Call Heartbeat
  void stopCallHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }
  
  // Join chat room
  void joinRoom(String roomId) {
    _socket?.emit('join_room', {'room_id': roomId});
  }
  
  // Leave chat room
  void leaveRoom(String roomId) {
    _socket?.emit('leave_room', {'room_id': roomId});
  }
  
  // Send message
  void sendMessage(String roomId, String message, {String messageType = 'text'}) {
    _socket?.emit('send_message', {
      'room_id': roomId,
      'message': message,
      'message_type': messageType,
    });
  }
  
  // Send typing status
  void sendTypingStatus(String roomId, bool isTyping) {
    _socket?.emit('typing', {
      'room_id': roomId,
      'is_typing': isTyping,
    });
  }
  
  // Mark message as read
  void markAsRead(String messageId) {
    _socket?.emit('mark_read', {
      'message_id': messageId,
    });
  }
  
  // Get chat rooms
  Future<List<ChatRoom>> getChatRooms() async {
    try {
      final response = await _apiService.get(AppConfig.getChatRoomsEndpoint);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ChatRoom.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting chat rooms', 'ChatService', e);
      return [];
    }
  }
  
  // Get chat messages
  Future<List<ChatMessage>> getChatMessages(String roomId, {int page = 1, int limit = 50}) async {
    try {
      final response = await _apiService.get(
        '${AppConfig.getChatMessagesEndpoint}/$roomId',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => ChatMessage.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting chat messages', 'ChatService', e);
      return [];
    }
  }
  
  // Create or get chat room
  Future<ChatRoom?> createOrGetChatRoom(String otherUserId) async {
    try {
      final response = await _apiService.post(
        AppConfig.getChatRoomsEndpoint,
        data: {
          'participant_id': otherUserId,
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ChatRoom.fromJson(response.data);
      }
      
      return null;
    } catch (e) {
      Logger.error('Error creating chat room', 'ChatService', e);
      return null;
    }
  }
  
  // Send message via API (for file uploads, etc.)
  Future<ChatMessage?> sendMessageViaApi(
    String roomId,
    String message, {
    String messageType = 'text',
    String? fileUrl,
    String? fileName,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.sendMessageEndpoint,
        data: {
          'room_id': roomId,
          'message': message,
          'message_type': messageType,
          if (fileUrl != null) 'file_url': fileUrl,
          if (fileName != null) 'file_name': fileName,
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ChatMessage.fromJson(response.data);
      }
      
      return null;
    } catch (e) {
      Logger.error('Error sending message', 'ChatService', e);
      return null;
    }
  }
}
