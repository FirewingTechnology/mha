class ChatRoomModel {
  final String roomId;
  final String name;
  final String role;
  final String specialty;
  final String lastMessage;
  final String lastTime;
  final int unread;
  final bool isOnline;
  final String otherUserId;

  ChatRoomModel({
    required this.roomId,
    required this.name,
    required this.role,
    required this.specialty,
    required this.lastMessage,
    required this.lastTime,
    required this.unread,
    required this.isOnline,
    required this.otherUserId,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    return ChatRoomModel(
      roomId: json['roomId'] ?? '',
      name: json['name'] ?? 'Unknown',
      role: json['role'] ?? 'Professional',
      specialty: json['specialty'] ?? '',
      lastMessage: json['lastMessage'] ?? '',
      lastTime: json['lastTime'] ?? '',
      unread: json['unread'] ?? 0,
      isOnline: json['isOnline'] ?? false,
      otherUserId: json['otherUserId'] ?? '',
    );
  }
}

class ChatMessageModel {
  final String messageId;
  final String? clientMessageId;
  final String sessionId;
  final String senderId;
  final String senderRole;
  final String receiverId;
  final String? receiverRole;
  final String text;
  final String type;
  final DateTime createdAt;
  final DateTime serverTimestamp;
  final DateTime? deliveredAt;
  final DateTime? readAt;
  final String status; // 'sending', 'sent', 'delivered', 'read', 'failed'

  // Backward compatibility getters
  String get id => messageId;
  String get roomId => sessionId;
  String get message => text;
  DateTime get timestamp => serverTimestamp;
  bool get read => status == 'read' || readAt != null;
  bool get delivered => status == 'delivered' || status == 'read' || deliveredAt != null || readAt != null;

  ChatMessageModel({
    required this.messageId,
    this.clientMessageId,
    required this.sessionId,
    required this.senderId,
    this.senderRole = 'user',
    required this.receiverId,
    this.receiverRole,
    required this.text,
    this.type = 'text',
    DateTime? createdAt,
    DateTime? serverTimestamp,
    this.deliveredAt,
    this.readAt,
    this.status = 'sent',
  })  : createdAt = createdAt ?? DateTime.now().toUtc(),
        serverTimestamp = serverTimestamp ?? (createdAt ?? DateTime.now().toUtc());

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final rawMsgId = (json['messageId'] ?? json['id'] ?? json['_id'] ?? '').toString();
    final rawClientMsgId = (json['clientMessageId'] ?? json['client_message_id'])?.toString();
    final finalMsgId = rawMsgId.isNotEmpty ? rawMsgId : (rawClientMsgId ?? 'msg_${DateTime.now().millisecondsSinceEpoch}');

    final rawSessionId = (json['sessionId'] ?? json['session_id'] ?? json['roomId'] ?? json['room_id'] ?? '').toString();
    final rawSenderId = (json['senderId'] ?? json['sender_id'] ?? '').toString();
    final rawSenderRole = (json['senderRole'] ?? json['sender_role'] ?? 'user').toString();
    final rawReceiverId = (json['receiverId'] ?? json['receiver_id'] ?? '').toString();
    final rawReceiverRole = (json['receiverRole'] ?? json['receiver_role'])?.toString();
    final rawText = (json['text'] ?? json['message'] ?? json['content'] ?? '').toString();
    final rawType = (json['type'] ?? 'text').toString();

    DateTime parseUtc(dynamic val) {
      if (val == null) return DateTime.now().toUtc();
      if (val is DateTime) return val.toUtc();
      return DateTime.tryParse(val.toString())?.toUtc() ?? DateTime.now().toUtc();
    }

    final createdAt = parseUtc(json['createdAt'] ?? json['created_at'] ?? json['timestamp'] ?? json['serverTimestamp']);
    final serverTimestamp = parseUtc(json['serverTimestamp'] ?? json['server_timestamp'] ?? json['timestamp'] ?? json['createdAt']);
    
    DateTime? deliveredAt;
    if (json['deliveredAt'] != null || json['delivered_at'] != null) {
      deliveredAt = parseUtc(json['deliveredAt'] ?? json['delivered_at']);
    }

    DateTime? readAt;
    if (json['readAt'] != null || json['read_at'] != null) {
      readAt = parseUtc(json['readAt'] ?? json['read_at']);
    }

    String status = (json['status'] ?? 'sent').toString().toLowerCase();
    if (json['read'] == true || readAt != null) {
      status = 'read';
    } else if (json['delivered'] == true || deliveredAt != null) {
      status = 'delivered';
    }

    return ChatMessageModel(
      messageId: finalMsgId,
      clientMessageId: rawClientMsgId,
      sessionId: rawSessionId,
      senderId: rawSenderId,
      senderRole: rawSenderRole,
      receiverId: rawReceiverId,
      receiverRole: rawReceiverRole,
      text: rawText,
      type: rawType,
      createdAt: createdAt,
      serverTimestamp: serverTimestamp,
      deliveredAt: deliveredAt,
      readAt: readAt,
      status: status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'messageId': messageId,
      'id': messageId,
      'clientMessageId': clientMessageId,
      'sessionId': sessionId,
      'roomId': sessionId,
      'senderId': senderId,
      'senderRole': senderRole,
      'receiverId': receiverId,
      'receiverRole': receiverRole,
      'text': text,
      'message': text,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
      'serverTimestamp': serverTimestamp.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'readAt': readAt?.toIso8601String(),
      'status': status,
      'delivered': delivered,
      'read': read,
    };
  }

  ChatMessageModel copyWith({
    String? messageId,
    String? clientMessageId,
    String? sessionId,
    String? senderId,
    String? senderRole,
    String? receiverId,
    String? receiverRole,
    String? text,
    String? type,
    DateTime? createdAt,
    DateTime? serverTimestamp,
    DateTime? deliveredAt,
    DateTime? readAt,
    String? status,
  }) {
    return ChatMessageModel(
      messageId: messageId ?? this.messageId,
      clientMessageId: clientMessageId ?? this.clientMessageId,
      sessionId: sessionId ?? this.sessionId,
      senderId: senderId ?? this.senderId,
      senderRole: senderRole ?? this.senderRole,
      receiverId: receiverId ?? this.receiverId,
      receiverRole: receiverRole ?? this.receiverRole,
      text: text ?? this.text,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      serverTimestamp: serverTimestamp ?? this.serverTimestamp,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      readAt: readAt ?? this.readAt,
      status: status ?? this.status,
    );
  }

  String get formattedTime {
    final localDt = serverTimestamp.toLocal();
    final hour = localDt.hour == 0 ? 12 : (localDt.hour > 12 ? localDt.hour - 12 : localDt.hour);
    final minute = localDt.minute.toString().padLeft(2, '0');
    final ampm = localDt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }
}

String getMessageUniqueKey(ChatMessageModel message) {
  // 1. If confirmed server messageId exists
  if (message.messageId.isNotEmpty &&
      !message.messageId.startsWith('temp_') &&
      !message.messageId.startsWith('msg_')) {
    return message.messageId;
  }
  // 2. If clientMessageId exists
  if (message.clientMessageId != null && message.clientMessageId!.isNotEmpty) {
    return message.clientMessageId!;
  }
  if (message.messageId.isNotEmpty) {
    return message.messageId;
  }
  // 3. Deterministic composite fallback
  return '${message.sessionId}_${message.senderId}_${message.serverTimestamp.millisecondsSinceEpoch}_${message.text.hashCode}';
}
