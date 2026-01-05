import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../widgets/chat_bubble.dart';

class ChatDetailScreen extends StatefulWidget {
  final String userName;
  final String? userImage;

  const ChatDetailScreen({
    super.key,
    required this.userName,
    this.userImage,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [
    ChatMessage(
      message: 'Hello! How are you feeling today?',
      isCurrentUser: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      senderName: 'Dr. Smith',
    ),
    ChatMessage(
      message: 'I am doing better, thank you for asking.',
      isCurrentUser: true,
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    ChatMessage(
      message: 'That\'s great! Please remember to take your medications on time.',
      isCurrentUser: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      senderName: 'Dr. Smith',
    ),
  ];

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ThemeConfig.primaryColor,
        title: Text(widget.userName),
        elevation: 2,
      ),
      body: Column(
        children: [
          // Messages List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ChatBubble(
                  message: message.message,
                  isCurrentUser: message.isCurrentUser,
                  timestamp: message.timestamp,
                  senderName: message.senderName,
                );
              },
            ),
          ),
          // Message Input
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Attachment Button
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  color: ThemeConfig.primaryColor,
                  onPressed: () {
                    // Open file picker
                  },
                ),
                // Text Input
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Emoji Button
                IconButton(
                  icon: const Icon(Icons.emoji_emotions_outlined),
                  color: ThemeConfig.primaryColor,
                  onPressed: () {
                    // Open emoji picker
                  },
                ),
                // Send Button
                Container(
                  decoration: BoxDecoration(
                    color: ThemeConfig.secondaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send),
                    color: Colors.white,
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    if (_messageController.text.isNotEmpty) {
      setState(() {
        _messages.add(
          ChatMessage(
            message: _messageController.text,
            isCurrentUser: true,
            timestamp: DateTime.now(),
          ),
        );
      });
      _messageController.clear();
    }
  }
}

class ChatMessage {
  final String message;
  final bool isCurrentUser;
  final DateTime timestamp;
  final String? senderName;

  ChatMessage({
    required this.message,
    required this.isCurrentUser,
    required this.timestamp,
    this.senderName,
  });
}
