import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../services/enhanced_chat_service.dart';

class ChatRequestsScreen extends StatefulWidget {
  final EnhancedChatService chatService;
  final String currentUserId;

  const ChatRequestsScreen({
    super.key,
    required this.chatService,
    required this.currentUserId,
  });

  @override
  State<ChatRequestsScreen> createState() => _ChatRequestsScreenState();
}

class _ChatRequestsScreenState extends State<ChatRequestsScreen> {
  final List<ChatRequest> _pendingRequests = [];
  final List<ChatRequest> _acceptedRequests = [];

  @override
  void initState() {
    super.initState();
    _setupListeners();
  }

  void _setupListeners() {
    widget.chatService.onChatRequest((request) {
      if (mounted) {
        setState(() {
          // Remove from current list
          _pendingRequests.removeWhere((r) => r.id == request.id);
          _acceptedRequests.removeWhere((r) => r.id == request.id);

          // Add to appropriate list
          if (request.status == 'pending') {
            _pendingRequests.add(request);
          } else if (request.status == 'accepted') {
            _acceptedRequests.add(request);
          }
        });
      }
    });
  }

  Future<void> _acceptRequest(ChatRequest request) async {
    try {
      await widget.chatService.acceptChatRequest(request.id, request.senderId);
      if (mounted) {
        setState(() {
          _pendingRequests.removeWhere((r) => r.id == request.id);
          _acceptedRequests.add(request);
        });
      }
      _showSnackBar('Chat request accepted!');
    } catch (e) {
      _showSnackBar('Failed to accept request: $e');
    }
  }

  Future<void> _rejectRequest(ChatRequest request) async {
    try {
      await widget.chatService.rejectChatRequest(request.id, request.senderId);
      if (mounted) {
        setState(() {
          _pendingRequests.removeWhere((r) => r.id == request.id);
        });
      }
      _showSnackBar('Chat request rejected');
    } catch (e) {
      _showSnackBar('Failed to reject request: $e');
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
        title: const Text('Chat Requests'),
        backgroundColor: ThemeConfig.primaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pending Requests
            if (_pendingRequests.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'Pending Requests (${_pendingRequests.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _pendingRequests.length,
                    itemBuilder: (context, index) {
                      final request = _pendingRequests[index];
                      return _buildRequestCard(request, isPending: true);
                    },
                  ),
                ],
              ),

            // Accepted Requests
            if (_acceptedRequests.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'Accepted Requests (${_acceptedRequests.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _acceptedRequests.length,
                    itemBuilder: (context, index) {
                      final request = _acceptedRequests[index];
                      return _buildRequestCard(request, isPending: false);
                    },
                  ),
                ],
              ),

            // Empty State
            if (_pendingRequests.isEmpty && _acceptedRequests.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.mail_outline,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No chat requests',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestCard(ChatRequest request, {required bool isPending}) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: ThemeConfig.primaryColor.withValues(alpha: 0.2),
                  child: Icon(
                    request.senderRole.toLowerCase() == 'psychiatrist'
                        ? Icons.medical_services
                        : Icons.person,
                    color: ThemeConfig.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.senderName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        request.senderRole,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        _formatDateTime(request.sentAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isPending) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _rejectRequest(request),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                    child: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _acceptRequest(request),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeConfig.primaryColor,
                    ),
                    child: const Text('Accept'),
                  ),
                ],
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Accepted',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
