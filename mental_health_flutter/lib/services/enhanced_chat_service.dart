import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class ChatRequest {
  final String id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String receiverId;
  final DateTime sentAt;
  final String status; // 'pending', 'accepted', 'rejected'

  ChatRequest({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.receiverId,
    required this.sentAt,
    required this.status,
  });

  factory ChatRequest.fromJson(Map<String, dynamic> json) {
    return ChatRequest(
      id: json['_id'] ?? '',
      senderId: json['sender_id'] ?? '',
      senderName: json['sender_name'] ?? '',
      senderRole: json['sender_role'] ?? '',
      receiverId: json['receiver_id'] ?? '',
      sentAt: DateTime.parse(json['sent_at'] ?? DateTime.now().toIso8601String()),
      status: json['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'sender_id': senderId,
      'sender_name': senderName,
      'sender_role': senderRole,
      'receiver_id': receiverId,
      'sent_at': sentAt.toIso8601String(),
      'status': status,
    };
  }
}

class ChatMessage {
  final String id;
  final String roomId;
  final String senderId;
  final String senderName;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final bool delivered;
  final bool read;

  ChatMessage({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.senderName,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    required this.delivered,
    required this.read,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['_id'] ?? '',
      roomId: json['room_id'] ?? '',
      senderId: json['sender_id'] ?? '',
      senderName: json['sender_name'] ?? 'Unknown',
      receiverId: json['receiver_id'] ?? '',
      content: json['content'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      delivered: json['delivered'] ?? false,
      read: json['read'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'room_id': roomId,
      'sender_id': senderId,
      'sender_name': senderName,
      'receiver_id': receiverId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'delivered': delivered,
      'read': read,
    };
  }
}

class EnhancedChatService {
  late io.Socket socket;
  final String baseUrl;
  final String token;
  final String userId;
  
  bool _isConnected = false;
  final List<Function(ChatMessage)> _messageListeners = [];
  final List<Function(ChatRequest)> _requestListeners = [];
  final List<Function(String)> _statusListeners = [];

  EnhancedChatService({
    required this.baseUrl,
    required this.token,
    required this.userId,
  });

  bool get isConnected => _isConnected;

  /// Initialize socket connection
  Future<void> connect() async {
    try {
      socket = io.io(baseUrl, <String, dynamic>{
        'auth': {
          'token': token,
        },
        'transports': ['websocket'],
        'reconnection': true,
        'reconnectionDelay': 1000,
        'reconnectionDelayMax': 5000,
        'reconnectionAttempts': 5,
      });

      socket.on('connect', (_) {
        _isConnected = true;
        debugPrint('Socket connected');
        _notifyStatusListeners('connected');
      });

      socket.on('disconnect', (_) {
        _isConnected = false;
        debugPrint('Socket disconnected');
        _notifyStatusListeners('disconnected');
      });

      socket.on('new_message', (data) {
        try {
          final message = ChatMessage.fromJson(data as Map<String, dynamic>);
          _notifyMessageListeners(message);
        } catch (e) {
          debugPrint('Error parsing message: $e');
        }
      });

      socket.on('chat_request', (data) {
        try {
          final request = ChatRequest.fromJson(data as Map<String, dynamic>);
          _notifyRequestListeners(request);
        } catch (e) {
          debugPrint('Error parsing chat request: $e');
        }
      });

      socket.on('request_accepted', (data) {
        try {
          final request = ChatRequest.fromJson(data as Map<String, dynamic>);
          _notifyRequestListeners(request);
        } catch (e) {
          debugPrint('Error parsing request acceptance: $e');
        }
      });

      socket.on('user_status', (data) {
        debugPrint('User status update: $data');
      });

      await Future.delayed(const Duration(seconds: 1));
    } catch (e) {
      debugPrint('Socket connection error: $e');
      rethrow;
    }
  }

  /// Send chat request to another user
  Future<void> sendChatRequest(String receiverId, String receiverName) async {
    try {
      socket.emit('send_chat_request', {
        'sender_id': userId,
        'receiver_id': receiverId,
        'receiver_name': receiverName,
        'sender_name': userId, // Get actual name from auth provider
      });
    } catch (e) {
      debugPrint('Error sending chat request: $e');
      rethrow;
    }
  }

  /// Accept chat request
  Future<void> acceptChatRequest(String requestId, String senderId) async {
    try {
      socket.emit('accept_chat_request', {
        'request_id': requestId,
        'sender_id': senderId,
        'receiver_id': userId,
      });
    } catch (e) {
      debugPrint('Error accepting chat request: $e');
      rethrow;
    }
  }

  /// Reject chat request
  Future<void> rejectChatRequest(String requestId, String senderId) async {
    try {
      socket.emit('reject_chat_request', {
        'request_id': requestId,
        'sender_id': senderId,
        'receiver_id': userId,
      });
    } catch (e) {
      debugPrint('Error rejecting chat request: $e');
      rethrow;
    }
  }

  /// Send message
  Future<void> sendMessage(String receiverId, String content) async {
    try {
      socket.emit('send_message', {
        'sender_id': userId,
        'receiver_id': receiverId,
        'content': content,
      });
    } catch (e) {
      debugPrint('Error sending message: $e');
      rethrow;
    }
  }

  /// Join chat room
  Future<void> joinRoom(String roomId) async {
    try {
      socket.emit('join_room', {
        'room_id': roomId,
        'user_id': userId,
      });
    } catch (e) {
      debugPrint('Error joining room: $e');
      rethrow;
    }
  }

  /// Mark message as read
  Future<void> markMessageAsRead(String messageId) async {
    try {
      socket.emit('mark_read', {
        'message_id': messageId,
        'user_id': userId,
      });
    } catch (e) {
      debugPrint('Error marking message as read: $e');
      rethrow;
    }
  }

  /// Register listener for incoming messages
  void onMessage(Function(ChatMessage) callback) {
    _messageListeners.add(callback);
  }

  /// Register listener for chat requests
  void onChatRequest(Function(ChatRequest) callback) {
    _requestListeners.add(callback);
  }

  /// Register listener for socket status
  void onStatusChange(Function(String) callback) {
    _statusListeners.add(callback);
  }

  void _notifyMessageListeners(ChatMessage message) {
    for (var listener in _messageListeners) {
      listener(message);
    }
  }

  void _notifyRequestListeners(ChatRequest request) {
    for (var listener in _requestListeners) {
      listener(request);
    }
  }

  void _notifyStatusListeners(String status) {
    for (var listener in _statusListeners) {
      listener(status);
    }
  }

  void dispose() {
    socket.disconnect();
    _messageListeners.clear();
    _requestListeners.clear();
    _statusListeners.clear();
  }

  /// Disconnect socket
  void disconnect() {
    dispose();
  }
}
