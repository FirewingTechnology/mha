import 'package:flutter/foundation.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();
  
  List<ChatRoom> _chatRooms = [];
  final Map<String, List<ChatMessage>> _messages = {};
  final Map<String, bool> _typingStatus = {};
  bool _isLoading = false;
  String? _errorMessage;
  bool _isConnected = false;
  
  List<ChatRoom> get chatRooms => _chatRooms;
  Map<String, List<ChatMessage>> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isConnected => _isConnected;
  
  ChatProvider() {
    // Set up callbacks
    _chatService.onMessageReceived = _handleNewMessage;
    _chatService.onTypingStatus = _handleTypingStatus;
    _chatService.onMessageRead = _handleMessageRead;
    _chatService.onConnected = _handleConnected;
    _chatService.onDisconnected = _handleDisconnected;
    _chatService.onError = _handleError;
  }
  
  // Connect to socket
  Future<void> connect(String userId) async {
    await _chatService.connect(userId);
  }
  
  // Disconnect from socket
  void disconnect() {
    _chatService.disconnect();
    _isConnected = false;
    notifyListeners();
  }
  
  // Get chat rooms
  Future<void> fetchChatRooms() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _chatRooms = await _chatService.getChatRooms();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Get chat messages
  Future<void> fetchMessages(String roomId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final messages = await _chatService.getChatMessages(roomId);
      _messages[roomId] = messages;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Join room
  void joinRoom(String roomId) {
    _chatService.joinRoom(roomId);
  }
  
  // Leave room
  void leaveRoom(String roomId) {
    _chatService.leaveRoom(roomId);
  }
  
  // Send message
  void sendMessage(String roomId, String message, {String messageType = 'text'}) {
    _chatService.sendMessage(roomId, message, messageType: messageType);
  }
  
  // Send typing status
  void sendTypingStatus(String roomId, bool isTyping) {
    _chatService.sendTypingStatus(roomId, isTyping);
  }
  
  // Mark as read
  void markAsRead(String messageId) {
    _chatService.markAsRead(messageId);
  }
  
  // Create or get chat room
  Future<ChatRoom?> createOrGetChatRoom(String otherUserId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final room = await _chatService.createOrGetChatRoom(otherUserId);
      
      if (room != null) {
        // Check if room already exists in list
        final index = _chatRooms.indexWhere((r) => r.id == room.id);
        if (index == -1) {
          _chatRooms.insert(0, room);
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return room;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }
  
  // Get typing status for a room
  bool isTypingInRoom(String roomId) {
    return _typingStatus[roomId] ?? false;
  }
  
  // Get messages for a room
  List<ChatMessage> getMessagesForRoom(String roomId) {
    return _messages[roomId] ?? [];
  }
  
  // Socket event handlers
  void _handleNewMessage(ChatMessage message) {
    // Add message to room
    if (_messages.containsKey(message.roomId)) {
      _messages[message.roomId]!.insert(0, message);
    } else {
      _messages[message.roomId] = [message];
    }
    
    // Update last message in chat room
    final roomIndex = _chatRooms.indexWhere((r) => r.id == message.roomId);
    if (roomIndex != -1) {
      final room = _chatRooms[roomIndex];
      _chatRooms[roomIndex] = ChatRoom(
        id: room.id,
        participantIds: room.participantIds,
        lastMessage: message.message,
        lastMessageAt: message.createdAt,
        unreadCount: room.unreadCount + 1,
        createdAt: room.createdAt,
        updatedAt: DateTime.now(),
        participants: room.participants,
        messages: room.messages,
      );
      
      // Move to top
      final updatedRoom = _chatRooms.removeAt(roomIndex);
      _chatRooms.insert(0, updatedRoom);
    }
    
    notifyListeners();
  }
  
  void _handleTypingStatus(String roomId, bool isTyping) {
    _typingStatus[roomId] = isTyping;
    notifyListeners();
  }
  
  void _handleMessageRead(ChatMessage message) {
    // Update message read status
    if (_messages.containsKey(message.roomId)) {
      final messageIndex = _messages[message.roomId]!.indexWhere((m) => m.id == message.id);
      if (messageIndex != -1) {
        _messages[message.roomId]![messageIndex] = message;
        notifyListeners();
      }
    }
  }
  
  void _handleConnected() {
    _isConnected = true;
    notifyListeners();
  }
  
  void _handleDisconnected() {
    _isConnected = false;
    notifyListeners();
  }
  
  void _handleError(String error) {
    _errorMessage = error;
    notifyListeners();
  }
  
  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  @override
  void dispose() {
    _chatService.disconnect();
    super.dispose();
  }
}
