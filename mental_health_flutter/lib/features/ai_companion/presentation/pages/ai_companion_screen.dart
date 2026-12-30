import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/ai_chat_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../screens/patient/assessments_screen.dart';

class AICompanionScreen extends ConsumerStatefulWidget {
  const AICompanionScreen({super.key});

  @override
  ConsumerState<AICompanionScreen> createState() => _AICompanionScreenState();
}

class _AICompanionScreenState extends ConsumerState<AICompanionScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _sendMessage({String? customText}) {
    final text = customText ?? _messageController.text;
    if (text.trim().isEmpty) return;
    
    if (customText == null) {
      _messageController.clear();
    }
    ref.read(aiChatControllerProvider.notifier).sendMessage(text);
    _scrollToBottom();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(aiChatControllerProvider);

    // Auto-scroll when new messages arrive
    ref.listen(aiChatControllerProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.auto_awesome_rounded, color: NivaraColors.primary, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Nivara AI Companion',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: NivaraColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.grey),
            tooltip: 'Clear Chat History',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Clear History?'),
                  content: const Text('This will delete your entire conversation with Nivara AI. This cannot be undone.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(aiChatControllerProvider.notifier).clearHistory();
                        Navigator.pop(context);
                      },
                      child: const Text('Clear', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (chatState.error != null)
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.red.shade100,
              width: double.infinity,
              child: Text(
                chatState.error!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            ),
          
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: chatState.messages.length,
              itemBuilder: (context, index) {
                final message = chatState.messages[index];
                final isUser = message.role == 'user';
                return _buildMessageBubble(message.content, isUser);
              },
            ),
          ),
          
          if (chatState.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryColor),
              ),
            ),
          
          _buildQuickReliefPrompts(),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildQuickReliefPrompts() {
    final prompts = [
      {'emoji': '🧘', 'text': 'I feel anxious & panicked', 'prompt': 'I am feeling very anxious right now. Can you ask me soothing questions and guide me to calm down?'},
      {'emoji': '😔', 'text': 'I feel sad & hopeless', 'prompt': 'I am feeling very sad and down today. Can you ask me some gentle questions to help me feel better?'},
      {'emoji': '🤯', 'text': 'Overwhelmed with stress', 'prompt': 'I am overwhelmed with severe stress right now. What should I do to feel relief immediately?'},
      {'emoji': '💔', 'text': 'Heartbreak / Relationship issue', 'prompt': 'I am struggling with relationship distress and heartbreak. Can you talk to me and help me process this?'},
      {'emoji': '😴', 'text': 'Can\'t sleep / Overthinking', 'prompt': 'I cannot fall asleep because of overthinking. Can you ask me calming questions to quiet my mind?'},
      {'emoji': '🩺', 'text': 'Detect Problem & Check Score', 'isAssessment': true},
    ];

    return Container(
      height: 44,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: prompts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = prompts[index];
          final isAssessment = item['isAssessment'] == true;
          return ActionChip(
            elevation: 1,
            backgroundColor: isAssessment ? const Color(0xFFFF6B35).withValues(alpha: 0.12) : Colors.white,
            side: BorderSide(
              color: isAssessment ? const Color(0xFFFF6B35) : Colors.grey.shade300,
              width: isAssessment ? 1.5 : 1.0,
            ),
            avatar: Text(item['emoji'] as String, style: const TextStyle(fontSize: 16)),
            label: Text(
              item['text'] as String,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: isAssessment ? FontWeight.bold : FontWeight.w500,
                color: isAssessment ? const Color(0xFFFF6B35) : AppTheme.textPrimary,
              ),
            ),
            onPressed: () {
              if (isAssessment) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AssessmentsScreen()),
                );
              } else {
                _sendMessage(customText: item['prompt'] as String);
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble(String content, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Text(
          content,
          style: GoogleFonts.inter(
            color: isUser ? Colors.white : AppTheme.textPrimary,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundLight,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: 'Type a message...',
                    border: InputBorder.none,
                  ),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: AppTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
