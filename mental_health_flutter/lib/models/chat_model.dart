import 'user_model.dart';

class ChatRoom {
  final String? id;
  final List<String> participantIds;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  List<User>? participants;
  List<ChatMessage>? messages;

  ChatRoom({
    this.id,
    required this.participantIds,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.createdAt,
    this.updatedAt,
    this.participants,
    this.messages,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      id: json['id']?.toString(),
      participantIds: json['participant_ids'] != null 
          ? List<String>.from(json['participant_ids'].map((x) => x.toString()))
          : json['participantIds'] != null 
          ? List<String>.from(json['participantIds'].map((x) => x.toString()))
          : [],
      lastMessage: json['last_message'] ?? json['lastMessage'],
      lastMessageAt: json['last_message_at'] != null ? DateTime.parse(json['last_message_at']) : 
                     json['lastMessageAt'] != null ? DateTime.parse(json['lastMessageAt']) : null,
      unreadCount: json['unread_count'] ?? json['unreadCount'] ?? 0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      participants: json['participants'] != null 
          ? List<User>.from(json['participants'].map((x) => User.fromJson(x)))
          : null,
      messages: json['messages'] != null 
          ? List<ChatMessage>.from(json['messages'].map((x) => ChatMessage.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'participant_ids': participantIds,
      if (lastMessage != null) 'last_message': lastMessage,
      if (lastMessageAt != null) 'last_message_at': lastMessageAt!.toIso8601String(),
      'unread_count': unreadCount,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (participants != null) 'participants': participants!.map((x) => x.toJson()).toList(),
      if (messages != null) 'messages': messages!.map((x) => x.toJson()).toList(),
    };
  }
}

class ChatMessage {
  final String? id;
  final String roomId;
  final String senderId;
  final String message;
  final String messageType; // text, image, file, emoji
  final String? fileUrl;
  final String? fileName;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  User? sender;

  ChatMessage({
    this.id,
    required this.roomId,
    required this.senderId,
    required this.message,
    this.messageType = 'text',
    this.fileUrl,
    this.fileName,
    this.isRead = false,
    this.readAt,
    this.createdAt,
    this.updatedAt,
    this.sender,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id']?.toString(),
      roomId: json['room_id']?.toString() ?? json['roomId']?.toString() ?? '',
      senderId: json['sender_id']?.toString() ?? json['senderId']?.toString() ?? '',
      message: json['message'] ?? '',
      messageType: json['message_type'] ?? json['messageType'] ?? 'text',
      fileUrl: json['file_url'] ?? json['fileUrl'],
      fileName: json['file_name'] ?? json['fileName'],
      isRead: json['is_read'] ?? json['isRead'] ?? false,
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at']) : 
              json['readAt'] != null ? DateTime.parse(json['readAt']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      sender: json['sender'] != null ? User.fromJson(json['sender']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'room_id': roomId,
      'sender_id': senderId,
      'message': message,
      'message_type': messageType,
      if (fileUrl != null) 'file_url': fileUrl,
      if (fileName != null) 'file_name': fileName,
      'is_read': isRead,
      if (readAt != null) 'read_at': readAt!.toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (sender != null) 'sender': sender!.toJson(),
    };
  }

  ChatMessage copyWith({
    String? id,
    String? roomId,
    String? senderId,
    String? message,
    String? messageType,
    String? fileUrl,
    String? fileName,
    bool? isRead,
    DateTime? readAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    User? sender,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      senderId: senderId ?? this.senderId,
      message: message ?? this.message,
      messageType: messageType ?? this.messageType,
      fileUrl: fileUrl ?? this.fileUrl,
      fileName: fileName ?? this.fileName,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sender: sender ?? this.sender,
    );
  }
}
