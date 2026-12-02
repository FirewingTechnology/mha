import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_health_flutter/features/chat/data/repositories/chat_repository_impl.dart';
import '../../../../core/socket/socket_manager.dart';
import 'package:mental_health_flutter/features/auth/presentation/controllers/auth_controller.dart';
import 'package:mental_health_flutter/features/chat/data/models/chat_model.dart';

class ChatState {
  final List<ChatRoomModel> rooms;
  final bool isLoading;
  final String? errorMessage;
  final Map<String, List<ChatMessageModel>> messagesByRoom;
  final Map<String, bool> typingUsers;
  final Map<String, int> unreadCounts;
  final String? activeRoomId;

  ChatState({
    this.rooms = const [],
    this.isLoading = false,
    this.errorMessage,
    this.messagesByRoom = const {},
    this.typingUsers = const {},
    this.unreadCounts = const {},
    this.activeRoomId,
  });

  ChatState copyWith({
    List<ChatRoomModel>? rooms,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    Map<String, List<ChatMessageModel>>? messagesByRoom,
    Map<String, bool>? typingUsers,
    Map<String, int>? unreadCounts,
    String? activeRoomId,
    bool clearActiveRoom = false,
  }) {
    return ChatState(
      rooms: rooms ?? this.rooms,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      messagesByRoom: messagesByRoom ?? this.messagesByRoom,
      typingUsers: typingUsers ?? this.typingUsers,
      unreadCounts: unreadCounts ?? this.unreadCounts,
      activeRoomId: clearActiveRoom ? null : (activeRoomId ?? this.activeRoomId),
    );
  }
}

final chatControllerProvider = StateNotifierProvider<ChatController, ChatState>((ref) {
  return ChatController(ref);
});

class ChatController extends StateNotifier<ChatState> {
  final Ref _ref;
  final Set<String> _seenMsgKeys = {};

  ChatController(this._ref) : super(ChatState()) {
    _initSocketListeners();
    fetchRooms();
  }

  String get _currentUserId {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) return '';
    return (user.id != null && user.id!.isNotEmpty)
        ? user.id!
        : (user.patientId ?? user.psychiatristId ?? user.counselorId ?? '');
  }

  String get _currentUserRole {
    final user = _ref.read(authControllerProvider).user;
    if (user == null) return 'user';
    return (user.role == 'user' || user.role == 'patient') ? 'user' : 'professional';
  }

  void setActiveRoom(String? roomId) {
    state = state.copyWith(activeRoomId: roomId, clearActiveRoom: roomId == null);
    if (roomId != null && roomId.isNotEmpty) {
      markAllAsRead(roomId);
    }
  }

  void _initSocketListeners() {
    final sm = SocketManager();

    // 1. Unified Message Receiving Pipeline
    void handleIncomingChatMessage(dynamic data) {
      if (data is! Map) return;
      final json = Map<String, dynamic>.from(data);
      final message = ChatMessageModel.fromJson(json);
      final targetSessionId = message.sessionId.isNotEmpty ? message.sessionId : (message.roomId.isNotEmpty ? message.roomId : '');
      if (targetSessionId.isEmpty) return;

      final uniqueKey = getMessageUniqueKey(message);
      debugPrint('[CHAT RECEIVED] sessionId=$targetSessionId messageId=${message.messageId} clientMessageId=${message.clientMessageId} senderId=${message.senderId} text=${message.text}');

      upsertMessage(targetSessionId, message);

      // If incoming message is for current user: emit delivery receipt
      final myId = _currentUserId;
      final isIncoming = message.senderId != myId && (message.receiverId == myId || message.receiverId.isEmpty);

      if (isIncoming) {
        sm.emit('message_delivered', {
          'sessionId': targetSessionId,
          'roomId': targetSessionId,
          'messageId': message.messageId,
          'messageIds': [message.messageId],
          'recipientId': myId,
        });

        // If user currently has this consultation screen active: emit read receipt
        if (state.activeRoomId == targetSessionId) {
          sm.emit('message_read', {
            'sessionId': targetSessionId,
            'roomId': targetSessionId,
            'messageId': message.messageId,
            'messageIds': [message.messageId],
            'readerId': myId,
          });
        }
      }

      fetchRooms();
    }

    sm.on('chat_message', handleIncomingChatMessage);
    sm.on('new_message', handleIncomingChatMessage);
    sm.on('message', handleIncomingChatMessage);
    sm.on('consultation_message', handleIncomingChatMessage);

    // 2. Server ACK Handler (Reconciles optimistic message)
    sm.on('chat_message_ack', (data) {
      if (data is! Map) return;
      final ackJson = Map<String, dynamic>.from(data);
      final clientMsgId = ackJson['clientMessageId']?.toString();
      final serverMsgId = (ackJson['messageId'] ?? ackJson['id'])?.toString();
      final sessionId = (ackJson['sessionId'] ?? ackJson['session_id'] ?? ackJson['roomId'] ?? '').toString();
      final serverTsStr = (ackJson['serverTimestamp'] ?? ackJson['timestamp'])?.toString();
      final serverTs = serverTsStr != null ? (DateTime.tryParse(serverTsStr)?.toUtc() ?? DateTime.now().toUtc()) : DateTime.now().toUtc();

      debugPrint('[CHAT ACK] sessionId=$sessionId messageId=$serverMsgId clientMessageId=$clientMsgId');

      if (clientMsgId != null && serverMsgId != null) {
        _seenMsgKeys.add(serverMsgId);
        _seenMsgKeys.add(clientMsgId);

        // Find room and upgrade optimistic message
        final targetRooms = sessionId.isNotEmpty
            ? [sessionId]
            : state.messagesByRoom.keys.toList();

        for (final r in targetRooms) {
          final roomMsgs = List<ChatMessageModel>.from(state.messagesByRoom[r] ?? []);
          final optIdx = roomMsgs.indexWhere((m) => m.clientMessageId == clientMsgId || m.messageId == clientMsgId);
          if (optIdx != -1) {
            final oldMsg = roomMsgs[optIdx];
            final upgraded = oldMsg.copyWith(
              messageId: serverMsgId,
              clientMessageId: clientMsgId,
              serverTimestamp: serverTs,
              status: 'sent',
            );
            roomMsgs[optIdx] = upgraded;
            roomMsgs.sort((a, b) => a.serverTimestamp.compareTo(b.serverTimestamp));

            final updated = Map<String, List<ChatMessageModel>>.from(state.messagesByRoom);
            updated[r] = roomMsgs;
            state = state.copyWith(messagesByRoom: updated);
            debugPrint('[OPTIMISTIC RECONCILED] clientMessageId=$clientMsgId -> messageId=$serverMsgId status=sent');
          }
        }
      }
    });

    // 3. Delivery Receipt Handler (Upgrades message status to 'delivered' ✓✓)
    void handleDelivered(dynamic data) {
      if (data is! Map) return;
      final delivJson = Map<String, dynamic>.from(data);
      final sessionId = (delivJson['sessionId'] ?? delivJson['session_id'] ?? delivJson['roomId'] ?? '').toString();
      final msgId = (delivJson['messageId'] ?? delivJson['id'])?.toString();
      final rawIds = delivJson['messageIds'];
      final List<String> msgIds = [];
      if (rawIds is List) {
        msgIds.addAll(rawIds.map((e) => e.toString()));
      }
      if (msgId != null && !msgIds.contains(msgId)) {
        msgIds.add(msgId);
      }
      final delivTsStr = delivJson['deliveredAt']?.toString();
      final delivTs = delivTsStr != null ? DateTime.tryParse(delivTsStr)?.toUtc() : DateTime.now().toUtc();

      debugPrint('[CHAT DELIVERED] sessionId=$sessionId messageIds=$msgIds');

      final targetRooms = sessionId.isNotEmpty ? [sessionId] : state.messagesByRoom.keys.toList();
      for (final r in targetRooms) {
        final roomMsgs = List<ChatMessageModel>.from(state.messagesByRoom[r] ?? []);
        bool changed = false;
        for (int i = 0; i < roomMsgs.length; i++) {
          final m = roomMsgs[i];
          if ((msgIds.contains(m.messageId) || (m.clientMessageId != null && msgIds.contains(m.clientMessageId))) || msgIds.isEmpty) {
            if (m.status != 'read') {
              roomMsgs[i] = m.copyWith(status: 'delivered', deliveredAt: delivTs);
              changed = true;
            }
          }
        }
        if (changed) {
          final updated = Map<String, List<ChatMessageModel>>.from(state.messagesByRoom);
          updated[r] = roomMsgs;
          state = state.copyWith(messagesByRoom: updated);
        }
      }
    }

    sm.on('message_delivered', handleDelivered);

    // 4. Read Receipt Handler (Upgrades message status to 'read' ✓✓ Seen)
    void handleRead(dynamic data) {
      if (data is! Map) return;
      final readJson = Map<String, dynamic>.from(data);
      final sessionId = (readJson['sessionId'] ?? readJson['session_id'] ?? readJson['roomId'] ?? '').toString();
      final msgId = (readJson['messageId'] ?? readJson['id'])?.toString();
      final rawIds = readJson['messageIds'];
      final List<String> msgIds = [];
      if (rawIds is List) {
        msgIds.addAll(rawIds.map((e) => e.toString()));
      }
      if (msgId != null && !msgIds.contains(msgId)) {
        msgIds.add(msgId);
      }
      final readTsStr = readJson['readAt']?.toString();
      final readTs = readTsStr != null ? DateTime.tryParse(readTsStr)?.toUtc() : DateTime.now().toUtc();

      debugPrint('[CHAT READ] sessionId=$sessionId messageIds=$msgIds');

      final targetRooms = sessionId.isNotEmpty ? [sessionId] : state.messagesByRoom.keys.toList();
      for (final r in targetRooms) {
        final roomMsgs = List<ChatMessageModel>.from(state.messagesByRoom[r] ?? []);
        bool changed = false;
        for (int i = 0; i < roomMsgs.length; i++) {
          final m = roomMsgs[i];
          if (msgIds.isEmpty || msgIds.contains(m.messageId) || (m.clientMessageId != null && msgIds.contains(m.clientMessageId))) {
            roomMsgs[i] = m.copyWith(status: 'read', readAt: readTs);
            changed = true;
          }
        }
        if (changed) {
          final updated = Map<String, List<ChatMessageModel>>.from(state.messagesByRoom);
          updated[r] = roomMsgs;
          state = state.copyWith(messagesByRoom: updated);
        }
      }
    }

    sm.on('message_read', handleRead);
    sm.on('messages_read', handleRead);
    sm.on('message_read_receipt', handleRead);

    // 5. Typing Indicators
    sm.on('typing_start', (data) {
      if (data is! Map) return;
      final sessId = (data['sessionId'] ?? data['roomId'] ?? '').toString();
      final senderId = (data['senderId'] ?? '').toString();
      if (sessId.isNotEmpty && senderId != _currentUserId) {
        final updated = Map<String, bool>.from(state.typingUsers);
        updated[sessId] = true;
        state = state.copyWith(typingUsers: updated);
      }
    });

    sm.on('typing_stop', (data) {
      if (data is! Map) return;
      final sessId = (data['sessionId'] ?? data['roomId'] ?? '').toString();
      final senderId = (data['senderId'] ?? '').toString();
      if (sessId.isNotEmpty && senderId != _currentUserId) {
        final updated = Map<String, bool>.from(state.typingUsers);
        updated[sessId] = false;
        state = state.copyWith(typingUsers: updated);
      }
    });

    // 6. Socket Reconnect Recovery
    sm.on('connect', (_) {
      debugPrint('[SOCKET CONNECTED] Re-synchronizing chat states...');
      final active = state.activeRoomId;
      if (active != null && active.isNotEmpty) {
        sm.joinConsultation(active);
        loadHistory(active);
      }
    });

    // 7. Expert Status Updates
    void handleStatusUpdate(dynamic data) {
      if (data is! Map) return;
      final expertId = (data['expertId'] ?? data['userId'] ?? '').toString();
      final status = (data['status'] ?? data['liveStatus'] ?? data['availability'] ?? '').toString().toLowerCase();
      final isOnline = data['isOnline'] == true || status == 'online' || status == 'available';

      if (expertId.isNotEmpty) {
        final updatedRooms = state.rooms.map((room) {
          if (room.otherUserId == expertId) {
            return ChatRoomModel(
              roomId: room.roomId,
              otherUserId: room.otherUserId,
              name: room.name,
              role: room.role,
              specialty: room.specialty,
              lastMessage: room.lastMessage,
              lastTime: room.lastTime,
              unread: room.unread,
              isOnline: isOnline,
            );
          }
          return room;
        }).toList();
        state = state.copyWith(rooms: updatedRooms);
      }
    }

    sm.on('expert_status_update', handleStatusUpdate);
    sm.on('user_status', handleStatusUpdate);
  }

  /// Centralized deduplication and chronological upsert mechanism.
  void upsertMessage(String sessionId, ChatMessageModel message) {
    if (sessionId.isEmpty) return;
    final updatedMessages = Map<String, List<ChatMessageModel>>.from(state.messagesByRoom);
    final roomMessages = List<ChatMessageModel>.from(updatedMessages[sessionId] ?? []);

    final clientMsgId = message.clientMessageId;
    final serverMsgId = (message.messageId.isNotEmpty &&
            !message.messageId.startsWith('temp_') &&
            !message.messageId.startsWith('msg_'))
        ? message.messageId
        : null;

    bool replaced = false;

    // 1. Check if matching messageId already exists -> update in place
    if (serverMsgId != null) {
      final existingIdx = roomMessages.indexWhere((m) => m.messageId == serverMsgId);
      if (existingIdx != -1) {
        roomMessages[existingIdx] = message;
        replaced = true;
      }
    }

    // 2. Check if matching clientMessageId exists -> upgrade optimistic message in place
    if (!replaced && clientMsgId != null && clientMsgId.isNotEmpty) {
      final optIdx = roomMessages.indexWhere((m) => m.clientMessageId == clientMsgId || m.messageId == clientMsgId);
      if (optIdx != -1) {
        roomMessages[optIdx] = message;
        replaced = true;
      }
    }

    // 3. Composite fallback check
    if (!replaced) {
      final key = getMessageUniqueKey(message);
      final compIdx = roomMessages.indexWhere((m) => getMessageUniqueKey(m) == key);
      if (compIdx != -1) {
        roomMessages[compIdx] = message;
        replaced = true;
      }
    }

    // 4. If not found in existing list -> insert
    if (!replaced) {
      roomMessages.add(message);
    }

    // 5. Always sort strictly ascending by serverTimestamp
    roomMessages.sort((a, b) => a.serverTimestamp.compareTo(b.serverTimestamp));

    updatedMessages[sessionId] = roomMessages;
    state = state.copyWith(messagesByRoom: updatedMessages);

    debugPrint('[CHAT UPSERT] sessionId=$sessionId totalMessages=${roomMessages.length}');
  }

  /// Fetches authoritative message history for a consultation session.
  Future<void> loadHistory(String sessionId) async {
    if (sessionId.isEmpty) return;
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final history = await repo.fetchMessageHistory(sessionId);
      if (history.isNotEmpty) {
        for (final msg in history) {
          upsertMessage(sessionId, msg);
        }
        debugPrint('[CHAT HISTORY_RECONCILED] sessionId=$sessionId count=${history.length}');
      }

      // If opening chat: mark incoming messages as delivered/read
      markAllAsRead(sessionId);
    } catch (e) {
      debugPrint('[LOAD HISTORY ERROR] $e');
    }
  }

  /// Sends a new chat message with instant optimistic rendering and socket dispatch.
  void sendMessage(String sessionId, String receiverId, String text) {
    if (sessionId.isEmpty || text.trim().isEmpty) return;
    final userId = _currentUserId;
    final role = _currentUserRole;
    final clientMsgId = 'msg_${DateTime.now().millisecondsSinceEpoch}_${userId.length > 4 ? userId.substring(0, 4) : userId}';
    final nowUtc = DateTime.now().toUtc();

    final payload = {
      'sessionId': sessionId,
      'roomId': sessionId,
      'room_id': sessionId,
      'senderId': userId,
      'sender_id': userId,
      'senderRole': role,
      'sender_role': role,
      'receiverId': receiverId,
      'receiver_id': receiverId,
      'message': text.trim(),
      'text': text.trim(),
      'clientMessageId': clientMsgId,
      'client_message_id': clientMsgId,
      'type': 'text',
      'timestamp': nowUtc.toIso8601String(),
      'serverTimestamp': nowUtc.toIso8601String(),
    };

    debugPrint('[CHAT SEND] sessionId=$sessionId senderId=$userId clientMessageId=$clientMsgId text=${text.trim()}');

    // 1. Optimistic message rendering
    final optimisticMsg = ChatMessageModel(
      messageId: clientMsgId,
      clientMessageId: clientMsgId,
      sessionId: sessionId,
      senderId: userId,
      senderRole: role,
      receiverId: receiverId,
      text: text.trim(),
      createdAt: nowUtc,
      serverTimestamp: nowUtc,
      status: 'sending',
    );
    upsertMessage(sessionId, optimisticMsg);

    // 2. Socket emission
    SocketManager().emit('chat_message', payload);
  }

  /// Marks all incoming unread messages as read and emits receipts.
  void markAllAsRead(String sessionId) {
    if (sessionId.isEmpty) return;
    final myId = _currentUserId;
    final roomMsgs = state.messagesByRoom[sessionId] ?? [];
    final unreadMsgIds = roomMsgs
        .where((m) => m.senderId != myId && !m.read && m.messageId.isNotEmpty)
        .map((m) => m.messageId)
        .toList();

    if (unreadMsgIds.isNotEmpty) {
      SocketManager().emit('message_read', {
        'sessionId': sessionId,
        'roomId': sessionId,
        'messageIds': unreadMsgIds,
        'readerId': myId,
      });

      // Optimistically mark as read in local state
      final updated = Map<String, List<ChatMessageModel>>.from(state.messagesByRoom);
      final list = List<ChatMessageModel>.from(roomMsgs);
      for (int i = 0; i < list.length; i++) {
        if (unreadMsgIds.contains(list[i].messageId)) {
          list[i] = list[i].copyWith(status: 'read', readAt: DateTime.now().toUtc());
        }
      }
      updated[sessionId] = list;
      state = state.copyWith(messagesByRoom: updated);
    }
  }

  /// Sends typing start / stop event.
  void sendTyping(String sessionId, bool isTyping) {
    if (sessionId.isEmpty) return;
    final ev = isTyping ? 'typing_start' : 'typing_stop';
    SocketManager().emit(ev, {
      'sessionId': sessionId,
      'roomId': sessionId,
      'senderId': _currentUserId,
    });
  }

  Future<void> fetchRooms() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final rooms = await repo.getChatRooms();
      state = state.copyWith(isLoading: false, rooms: rooms);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}
