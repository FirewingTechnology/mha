import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../services/enhanced_chat_service.dart';
import '../../models/user_model.dart';

class EnhancedChatDetailScreen extends StatefulWidget {
  final String userId;
  final String userName;
  final String userRole;
  final String userPhone;
  final String userEmail;
  final String? userAvatar;
  final String currentUserId;
  final EnhancedChatService chatService;

  const EnhancedChatDetailScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.userPhone,
    required this.userEmail,
    this.userAvatar,
    required this.currentUserId,
    required this.chatService,
  });

  @override
  State<EnhancedChatDetailScreen> createState() => _EnhancedChatDetailScreenState();
}

class _EnhancedChatDetailScreenState extends State<EnhancedChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isRequestSent = false;
  bool _isRequestAccepted = false;
  bool _isRequestPending = false;
  String? _roomId;

  @override
  void initState() {
    super.initState();
    _setupChatListeners();
  }

  void _setupChatListeners() {
    widget.chatService.onMessage((message) {
      if (mounted) {
        setState(() {
          if (message.senderId == widget.userId || message.receiverId == widget.userId) {
            _messages.add(message);
            _messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          }
        });
      }
    });

    widget.chatService.onChatRequest((request) {
      if (mounted) {
        setState(() {
          if (request.senderId == widget.userId || request.receiverId == widget.userId) {
            _handleRequestUpdate(request);
          }
        });
      }
    });
  }

  void _handleRequestUpdate(ChatRequest request) {
    switch (request.status) {
      case 'pending':
        _isRequestPending = true;
        break;
      case 'accepted':
        _isRequestAccepted = true;
        _isRequestPending = false;
        _showSnackBar('Chat request accepted!');
        break;
      case 'rejected':
        _isRequestPending = false;
        _showSnackBar('Chat request was rejected');
        break;
    }
  }

  Future<void> _sendChatRequest() async {
    try {
      await widget.chatService.sendChatRequest(widget.userId, widget.userName);
      setState(() {
        _isRequestSent = true;
        _isRequestPending = true;
      });
      _showSnackBar('Chat request sent to ${widget.userName}');
    } catch (e) {
      _showSnackBar('Failed to send request: $e');
    }
  }

  Future<void> _acceptRequest() async {
    try {
      await widget.chatService.acceptChatRequest('request_id', widget.userId);
      setState(() {
        _isRequestAccepted = true;
        _isRequestPending = false;
      });
      _showSnackBar('Chat request accepted!');
    } catch (e) {
      _showSnackBar('Failed to accept request: $e');
    }
  }

  Future<void> _rejectRequest() async {
    try {
      await widget.chatService.rejectChatRequest('request_id', widget.userId);
      setState(() {
        _isRequestPending = false;
      });
      Navigator.pop(context);
    } catch (e) {
      _showSnackBar('Failed to reject request: $e');
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty) return;

    try {
      final content = _messageController.text;
      _messageController.clear();
      
      await widget.chatService.sendMessage(widget.userId, content);
    } catch (e) {
      _showSnackBar('Failed to send message: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.userName),
            Text(
              widget.userRole,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: ThemeConfig.primaryColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          // User Info Card
          Container(
            color: Colors.grey[100],
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: ThemeConfig.primaryColor.withOpacity(0.2),
                  backgroundImage: widget.userAvatar != null
                      ? NetworkImage(widget.userAvatar!)
                      : null,
                  child: widget.userAvatar == null
                      ? Icon(
                          widget.userRole.toLowerCase() == 'psychiatrist'
                              ? Icons.medical_services
                              : Icons.person,
                          color: ThemeConfig.primaryColor,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.userName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.userRole,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.info_outline),
                  onPressed: _showUserInfo,
                  tooltip: 'View contact information',
                ),
              ],
            ),
          ),

          // Chat Request Status or Messages
          if (!_isRequestAccepted)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock_outline,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    if (_isRequestPending)
                      const Text(
                        'Chat request pending...',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      )
                    else
                      Column(
                        children: [
                          const Text(
                            'Send a chat request to start messaging',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: _sendChatRequest,
                            icon: const Icon(Icons.send),
                            label: const Text('Send Chat Request'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ThemeConfig.primaryColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            )
          else
            // Messages List
            Expanded(
              child: ListView.builder(
                reverse: true,
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  final isCurrentUser = message.senderId == widget.currentUserId;
                  return _buildMessageBubble(message, isCurrentUser);
                },
              ),
            ),

          // Message Input
          if (_isRequestAccepted)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FloatingActionButton(
                    mini: true,
                    onPressed: _sendMessage,
                    backgroundColor: ThemeConfig.primaryColor,
                    child: const Icon(Icons.send, size: 20),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isCurrentUser) {
    return Align(
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isCurrentUser ? ThemeConfig.primaryColor : Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isCurrentUser ? Colors.white : Colors.black,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message.timestamp),
              style: TextStyle(
                fontSize: 11,
                color: isCurrentUser ? Colors.white70 : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUserInfo() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Contact Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Name', widget.userName),
            _buildInfoRow('Role', widget.userRole),
            _buildInfoRow('Phone', widget.userPhone),
            _buildInfoRow('Email', widget.userEmail),
            const SizedBox(height: 16),
            if (widget.userRole.toLowerCase() == 'psychiatrist')
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Prescriptions from psychiatrist will include letter template',
                        style: TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (time.day == now.day && time.month == now.month && time.year == now.year) {
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    }
    return '${time.day}/${time.month}';
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}
