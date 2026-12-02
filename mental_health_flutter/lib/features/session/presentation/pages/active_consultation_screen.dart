import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/socket/socket_manager.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../wallet/presentation/controllers/wallet_controller.dart';
import '../controllers/consultation_controller.dart';
import '../../data/models/consultation_models.dart';
import '../widgets/consultation_receipt_dialog.dart';
import '../../../chat/data/models/chat_model.dart';
import '../../../chat/presentation/controllers/chat_controller.dart';

class ActiveConsultationScreen extends ConsumerStatefulWidget {
  const ActiveConsultationScreen({super.key});

  @override
  ConsumerState<ActiveConsultationScreen> createState() => _ActiveConsultationScreenState();
}

class _ActiveConsultationScreenState extends ConsumerState<ActiveConsultationScreen> {
  final TextEditingController _msgCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _isMuted = false;
  bool _isSpeakerOn = true;
  bool _isVideoEnabled = true;
  bool _showScrollToBottomBadge = false;
  Timer? _typingDebounce;
  int _lastMsgCount = 0;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initSessionChat();
    });
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _typingDebounce?.cancel();
    ref.read(chatControllerProvider.notifier).setActiveRoom(null);
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final maxScroll = _scrollCtrl.position.maxScrollExtent;
    final currentScroll = _scrollCtrl.position.pixels;
    final isFarFromBottom = (maxScroll - currentScroll) > 160;

    if (isFarFromBottom != _showScrollToBottomBadge) {
      setState(() {
        _showScrollToBottomBadge = isFarFromBottom;
      });
    }
  }

  void _initSessionChat() {
    final session = ref.read(consultationControllerProvider).session;
    final sessionId = session?.sessionId ?? '';
    if (sessionId.isNotEmpty) {
      SocketManager().joinConsultation(sessionId);
      ref.read(chatControllerProvider.notifier).setActiveRoom(sessionId);
      ref.read(chatControllerProvider.notifier).loadHistory(sessionId);
    }
  }

  void _sendMessage() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    final session = ref.read(consultationControllerProvider).session;
    if (session == null) return;

    ref.read(chatControllerProvider.notifier).sendMessage(
          session.sessionId,
          session.expertId,
          text,
        );

    _msgCtrl.clear();
    _typingDebounce?.cancel();
    ref.read(chatControllerProvider.notifier).sendTyping(session.sessionId, false);
    _scrollToBottom(animate: true);
  }

  void _onTextChanged(String val) {
    final session = ref.read(consultationControllerProvider).session;
    if (session == null) return;

    ref.read(chatControllerProvider.notifier).sendTyping(session.sessionId, true);
    _typingDebounce?.cancel();
    _typingDebounce = Timer(const Duration(seconds: 2), () {
      ref.read(chatControllerProvider.notifier).sendTyping(session.sessionId, false);
    });
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        if (animate) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutQuad,
          );
        } else {
          _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
        }
      }
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  String _formatDateSeparator(DateTime date) {
    final now = DateTime.now();
    final local = date.toLocal();
    if (_isSameDay(local, now)) return 'TODAY';
    final yesterday = now.subtract(const Duration(days: 1));
    if (_isSameDay(local, yesterday)) return 'YESTERDAY';
    const months = ['JANUARY', 'FEBRUARY', 'MARCH', 'APRIL', 'MAY', 'JUNE', 'JULY', 'AUGUST', 'SEPTEMBER', 'OCTOBER', 'NOVEMBER', 'DECEMBER'];
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  void _showEndConfirmDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "End Consultation?",
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(
          "Your live consultation will be ended and final billing settled strictly per-minute on the backend.",
          style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              "Continue",
              style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: const Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(consultationControllerProvider.notifier).endConsultation();
            },
            child: Text(
              "End & Settle",
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(consultationControllerProvider);
    final session = state.session;

    if (state.status == ConsultationStatus.ended && state.receipt != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => ConsultationReceiptDialog(
            receipt: state.receipt!,
            onClose: () {
              ref.read(consultationControllerProvider.notifier).resetToIdle();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        );
      });
    }

    if (session == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline_rounded, size: 64, color: AppTheme.primaryColor),
              const SizedBox(height: 16),
              Text(
                "Consultation Concluded",
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                child: const Text("Return Home", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final mode = session.mode;
    final chatState = ref.watch(chatControllerProvider);

    // Retrieve canonical message list sorted chronologically (oldest -> newest)
    final candidateRooms = [
      session.sessionId,
      if (session.expertId.isNotEmpty) session.expertId,
    ];
    final Set<String> seenKeys = {};
    final List<ChatMessageModel> chatMessages = [];
    for (final r in candidateRooms) {
      if (r.isEmpty) continue;
      final list = chatState.messagesByRoom[r];
      if (list != null) {
        for (final m in list) {
          final k = getMessageUniqueKey(m);
          if (!seenKeys.contains(k)) {
            seenKeys.add(k);
            chatMessages.add(m);
          }
        }
      }
    }
    chatMessages.sort((a, b) => a.serverTimestamp.compareTo(b.serverTimestamp));

    // Auto-scroll on new message if user is near bottom
    if (chatMessages.length != _lastMsgCount) {
      _lastMsgCount = chatMessages.length;
      if (!_showScrollToBottomBadge) {
        _scrollToBottom(animate: true);
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _showEndConfirmDialog();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEFEAE2),
        body: SafeArea(
          child: Column(
            children: [
              // 1. Live Consultation Header
              _buildLiveHeader(session, state),

              // 2. Low Balance Warning Banner (if any)
              if (state.warningLevel == 'LOW_BALANCE_WARNING' ||
                  state.warningLevel == 'CRITICAL_BALANCE_WARNING' ||
                  state.warningLevel == 'LOW' ||
                  state.warningLevel == 'CRITICAL')
                _buildWarningBanner(state),

              // 3. Body View based on Mode
              Expanded(
                child: mode == ConsultationMode.chat
                    ? Stack(
                        children: [
                          _buildChatBody(chatMessages, chatState),
                          if (_showScrollToBottomBadge)
                            Positioned(
                              bottom: 16,
                              right: 16,
                              child: _buildScrollToBottomButton(),
                            ),
                        ],
                      )
                    : (mode == ConsultationMode.voice
                        ? _buildVoiceBody(session, state)
                        : _buildVideoBody(session, state)),
              ),

              // 4. Footer Input (for Chat) or Controls (for Voice/Video)
              if (mode == ConsultationMode.chat) _buildChatInput(session),
              if (mode == ConsultationMode.voice || mode == ConsultationMode.video) _buildCallControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveHeader(ConsultationSessionModel session, ConsultationState state) {
    final reqName = state.request?.expertName;
    final expertDisplayName = (session.expertName.isNotEmpty && session.expertName != 'Professional' && session.expertName != 'Expert')
        ? session.expertName
        : (reqName != null && reqName.isNotEmpty && reqName != 'Professional'
            ? reqName
            : 'Dr. Kiran Patil');

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Professional Avatar
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFF1F5F9),
                backgroundImage: session.expertPhoto != null && session.expertPhoto!.isNotEmpty
                    ? NetworkImage(session.expertPhoto!)
                    : null,
                child: session.expertPhoto == null || session.expertPhoto!.isEmpty
                    ? Text(
                        expertDisplayName.isNotEmpty ? expertDisplayName[0].toUpperCase() : 'P',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                      )
                    : null,
              ),
              const SizedBox(width: 10),

              // Name and Rate
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            expertDisplayName,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: const Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_rounded, color: Colors.blue, size: 14),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          "₹${session.ratePerMinute.toStringAsFixed(0)}/min",
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Text(
                            "LIVE",
                            style: GoogleFonts.inter(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Live UI Timer Badge (Astrotalk style)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.amber.shade50, Colors.orange.shade50],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.shade300, width: 1.2),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 14, color: Color(0xFFD97706)),
                    const SizedBox(width: 4),
                    Text(
                      _formatDuration(state.uiElapsedSeconds),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // End Button
              OutlinedButton(
                onPressed: _showEndConfirmDialog,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.errorColor, width: 1.2),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  backgroundColor: AppTheme.errorColor.withValues(alpha: 0.05),
                ),
                child: Text(
                  "End Chat",
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.errorColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Astrotalk Running Cost & Wallet Status
          Consumer(
            builder: (context, ref, _) {
              final wallet = ref.watch(walletControllerProvider);
              final billableMins = state.uiElapsedSeconds > 0 ? ((state.uiElapsedSeconds + 59) ~/ 60) : 0;
              final runningCost = billableMins * session.ratePerMinute;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.currency_rupee_rounded, size: 12, color: Color(0xFF64748B)),
                        Text(
                          "Running Cost: ₹${runningCost.toStringAsFixed(0)} ($billableMins min)",
                          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF334155)),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_outlined, size: 12, color: Color(0xFF028A6B)),
                        const SizedBox(width: 3),
                        Text(
                          "Wallet: ₹${wallet.balance.toStringAsFixed(0)}",
                          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF028A6B)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(ConsultationState state) {
    final isCritical = state.warningLevel == 'CRITICAL_BALANCE_WARNING' || state.warningLevel == 'CRITICAL';
    final bg = isCritical ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB);
    final border = isCritical ? const Color(0xFFFECACA) : const Color(0xFFFDE68A);
    final iconColor = isCritical ? Colors.red.shade700 : Colors.amber.shade800;
    final textColor = isCritical ? Colors.red.shade900 : Colors.amber.shade900;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: iconColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              state.warningMessage ?? (isCritical ? "Low balance. Please recharge now." : "Wallet balance getting low."),
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: textColor),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Please navigate to Wallet to add balance.")),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: iconColor,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text("Top Up", style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBody(List<ChatMessageModel> messages, ChatState chatState) {
    final currentUser = ref.watch(authControllerProvider).user;
    final myId = (currentUser?.id != null && currentUser!.id!.isNotEmpty)
        ? currentUser.id!
        : (currentUser?.patientId ?? currentUser?.psychiatristId ?? currentUser?.counselorId ?? '');
    final isUserRole = currentUser?.role == 'user' || currentUser?.role == 'patient';
    final isTyping = chatState.typingUsers[ref.read(consultationControllerProvider).session?.sessionId ?? ''] == true;

    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemCount: messages.length + (isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length && isTyping) {
          return _buildTypingBubble();
        }

        final msg = messages[index];
        final isMe = msg.senderId == myId ||
            (msg.senderRole.isNotEmpty && (isUserRole == (msg.senderRole == 'user' || msg.senderRole == 'patient')));

        final showDateHeader = index == 0 || !_isSameDay(messages[index - 1].serverTimestamp, msg.serverTimestamp);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDateHeader) _buildDateSeparatorBadge(msg.serverTimestamp),
            _buildMessageBubble(msg, isMe),
          ],
        );
      },
    );
  }

  Widget _buildDateSeparatorBadge(DateTime date) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          _formatDateSeparator(date),
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF54656F),
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel msg, bool isMe) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
            minWidth: 72,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFFDCF8C6) : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(12),
                topRight: const Radius.circular(12),
                bottomLeft: isMe ? const Radius.circular(12) : const Radius.circular(2),
                bottomRight: isMe ? const Radius.circular(2) : const Radius.circular(12),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            padding: const EdgeInsets.only(left: 11, right: 10, top: 8, bottom: 6),
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6, bottom: 2),
                  child: Text(
                    msg.text,
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      color: const Color(0xFF111B21),
                      height: 1.35,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      msg.formattedTime,
                      style: GoogleFonts.inter(
                        fontSize: 10.5,
                        color: const Color(0xFF667781),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 3),
                      _buildStatusIndicator(msg),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(ChatMessageModel msg) {
    switch (msg.status) {
      case 'sending':
        return const Icon(Icons.access_time_rounded, size: 11, color: Color(0xFF8696A0));
      case 'read':
        return const Icon(Icons.done_all_rounded, size: 15, color: Color(0xFF34B7F1));
      case 'delivered':
        return const Icon(Icons.done_all_rounded, size: 15, color: Color(0xFF8696A0));
      case 'failed':
        return const Icon(Icons.error_outline_rounded, size: 14, color: Colors.redAccent);
      case 'sent':
      default:
        return const Icon(Icons.check_rounded, size: 14, color: Color(0xFF8696A0));
    }
  }

  Widget _buildTypingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 4, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Typing",
              style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: const Color(0xFF64748B)),
            ),
            const SizedBox(width: 6),
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 1.8, color: AppTheme.primaryColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollToBottomButton() {
    return FloatingActionButton.small(
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF54656F),
      elevation: 3,
      onPressed: () => _scrollToBottom(animate: true),
      child: const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
    );
  }

  Widget _buildChatInput(ConsultationSessionModel session) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFF0F2F5),
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 14),
                    Expanded(
                      child: TextField(
                        controller: _msgCtrl,
                        maxLines: 4,
                        minLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: "Type a message...",
                          hintStyle: GoogleFonts.inter(color: const Color(0xFF8696A0), fontSize: 14.5),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onChanged: _onTextChanged,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: const Color(0xFF00A884),
              radius: 20,
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceBody(ConsultationSessionModel session, ConsultationState state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
            ),
            child: Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor,
                ),
                child: const Icon(Icons.mic_rounded, color: Colors.white, size: 48),
              ),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(0.95, 0.95), end: const Offset(1.1, 1.1)),
          const SizedBox(height: 24),
          Text(
            session.expertName,
            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 6),
          Text(
            "Voice Consultation in Progress",
            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoBody(ConsultationSessionModel session, ConsultationState state) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 48,
              backgroundColor: Colors.white24,
              child: Icon(Icons.videocam_rounded, color: Colors.white, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              session.expertName,
              style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              "Video Stream Connected",
              style: GoogleFonts.inter(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallControls() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            onPressed: () => setState(() => _isMuted = !_isMuted),
            icon: Icon(_isMuted ? Icons.mic_off_rounded : Icons.mic_rounded, size: 28),
            color: _isMuted ? Colors.redAccent : const Color(0xFF64748B),
          ),
          IconButton(
            onPressed: () => setState(() => _isSpeakerOn = !_isSpeakerOn),
            icon: Icon(_isSpeakerOn ? Icons.volume_up_rounded : Icons.volume_down_rounded, size: 28),
            color: const Color(0xFF64748B),
          ),
          IconButton(
            onPressed: () => setState(() => _isVideoEnabled = !_isVideoEnabled),
            icon: Icon(_isVideoEnabled ? Icons.videocam_rounded : Icons.videocam_off_rounded, size: 28),
            color: _isVideoEnabled ? const Color(0xFF64748B) : Colors.redAccent,
          ),
          ElevatedButton(
            onPressed: _showEndConfirmDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(16),
            ),
            child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }
}
