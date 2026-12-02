import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/chat_controller.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:mental_health_flutter/features/auth/presentation/controllers/auth_controller.dart';
import '../../../../core/socket/socket_manager.dart';
import 'package:mental_health_flutter/features/chat/data/models/chat_model.dart';
import 'package:mental_health_flutter/features/session/presentation/controllers/consultation_controller.dart';
import 'package:mental_health_flutter/features/wallet/presentation/controllers/wallet_controller.dart';
import 'package:mental_health_flutter/features/auth/data/models/user_model.dart';
import 'package:mental_health_flutter/features/session/presentation/widgets/live_session_wallet_tracker.dart';

class ChatDetailScreen extends ConsumerStatefulWidget {
  final String roomId;
  final String otherUserId;
  final String otherUserName;
  final bool isOnline;
  final bool embeddedInSession;
  final String? sessionId;
  final double? ratePerMinute;
  final String? sessionType;
  final VoidCallback? onBalanceDepleted;

  const ChatDetailScreen({
    super.key,
    required this.roomId,
    required this.otherUserId,
    required this.otherUserName,
    this.isOnline = false,
    this.embeddedInSession = false,
    this.sessionId,
    this.ratePerMinute,
    this.sessionType,
    this.onBalanceDepleted,
  });

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final TextEditingController _msgCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _isConnected = true;
  late bool _isExpertOnline;
  Timer? _connectionCheckTimer;
  Timer? _liveSessionTimer;
  int _elapsedSeconds = 0;
  int _remainingAffordableSeconds = 0;
  bool _sessionEnded = false;
  bool _isEndingSession = false;

  @override
  void initState() {
    super.initState();
    _isExpertOnline = widget.isOnline;
    _initSocketListeners();
    _checkSocketConnection();
    _connectionCheckTimer = Timer.periodic(const Duration(seconds: 3), (_) => _checkSocketConnection());
    
    // Join room and load canonical history
    final activeId = widget.sessionId ?? widget.roomId;
    if (activeId.isNotEmpty) {
      SocketManager().joinConsultation(activeId);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(chatControllerProvider.notifier).setActiveRoom(activeId);
        ref.read(chatControllerProvider.notifier).loadHistory(activeId);
      });
    }

    // Initial calculation of affordable remaining seconds
    final wallet = ref.read(walletControllerProvider);
    final rate = widget.ratePerMinute ?? 15.0;
    if (wallet.balance > 0 && rate > 0) {
      _remainingAffordableSeconds = (wallet.balance / rate * 60).floor();
    }

    // Live ticking timer for Astrotalk-style sessions
    if (widget.sessionId != null || widget.embeddedInSession) {
      _liveSessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted && !_sessionEnded) {
          setState(() {
            _elapsedSeconds++;
            if (_remainingAffordableSeconds > 0) {
              _remainingAffordableSeconds--;
            }
          });
        }
      });
    }
  }

  String _formatDuration(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Future<void> _checkSocketConnection() async {
    await SocketManager().connect();
    final socket = SocketManager().socket;
    final connected = socket?.connected ?? true;
    if (connected != _isConnected && mounted) {
      setState(() {
        _isConnected = connected;
      });
    }
  }

  void _initSocketListeners() {
    final sm = SocketManager();
    sm.on('connect', (_) {
      if (mounted) setState(() => _isConnected = true);
      final activeId = widget.sessionId ?? widget.roomId;
      if (activeId.isNotEmpty) {
        sm.joinConsultation(activeId);
      }
      // Query current expert status when connected
      sm.emit('get_user_status', {'userIds': [widget.otherUserId]});
      sm.emit('check_user_status', {'userId': widget.otherUserId});
    });
    sm.on('disconnect', (_) {
      if (mounted) setState(() => _isConnected = false);
    });

    sm.on('error', (data) {
      if (data is Map && mounted) {
        final errorMsg = data['error'] ?? 'An error occurred while sending the message.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg.toString()),
            backgroundColor: AppTheme.errorColor,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    });

    // ── CANONICAL SESSION TERMINATION LISTENER (Synchronization Guarantee) ──
    void handleSessionEnded(dynamic data) {
      if (!mounted || _sessionEnded) return;
      if (data is Map) {
        final incomingSid = (data['sessionId'] ?? data['session_id'])?.toString();
        final currentSid = widget.sessionId ?? widget.roomId;
        if (incomingSid != null && currentSid.isNotEmpty && incomingSid != currentSid && !currentSid.contains(incomingSid) && !incomingSid.contains(currentSid)) {
          return;
        }
      }

      setState(() {
        _sessionEnded = true;
      });

      _liveSessionTimer?.cancel();
      _connectionCheckTimer?.cancel();

      // Refresh wallet & statistics
      ref.read(walletControllerProvider.notifier).fetchAll();

      Map<String, dynamic>? receiptData;
      if (data is Map) {
        if (data['receipt'] is Map) {
          receiptData = Map<String, dynamic>.from(data['receipt']);
        } else {
          receiptData = Map<String, dynamic>.from(data);
        }
      }

      _showConsultationEndedModal(receiptData);
    }

    sm.on('consultation_ended', handleSessionEnded);
    sm.on('consultation_auto_terminated', handleSessionEnded);
    sm.on('session.ended', handleSessionEnded);
    sm.on('session_ended', handleSessionEnded);

    // ── SERVER-AUTHORITATIVE COUNTDOWN TICK ──
    sm.on('consultation_tick', (data) {
      if (!mounted || data is! Map) return;
      final tickSid = (data['sessionId'] ?? data['session_id'])?.toString();
      final currentSid = widget.sessionId ?? widget.roomId;
      if (tickSid != null && currentSid.isNotEmpty && tickSid != currentSid && !currentSid.contains(tickSid) && !tickSid.contains(currentSid)) {
        return;
      }

      final remSec = (data['remainingAffordableSeconds'] as num?)?.toInt() ??
          (((data['remainingAffordableMinutes'] as num?)?.toInt() ?? 0) * 60);
      final elapSec = (data['elapsedSeconds'] as num?)?.toInt();
      final availBal = (data['availableBalance'] as num?)?.toDouble();

      setState(() {
        if (remSec > 0) _remainingAffordableSeconds = remSec;
        if (elapSec != null && elapSec > 0) _elapsedSeconds = elapSec;
      });

      if (availBal != null) {
        ref.read(walletControllerProvider.notifier).updateBalance(availBal);
      }
    });

    void updateStatusFromPayload(dynamic data) {
      if (data is Map && mounted) {
        final expertId = (data['expertId'] ?? data['userId'] ?? '').toString();
        if (expertId.isEmpty || expertId == widget.otherUserId) {
          final status = (data['status'] ?? data['liveStatus'] ?? data['availability'] ?? '').toString().toLowerCase();
          final online = data['isOnline'] == true || status == 'online' || status == 'available';
          setState(() {
            _isExpertOnline = online;
          });
        }
      }
    }

    sm.on('expert_status_update', updateStatusFromPayload);
    sm.on('user_status', updateStatusFromPayload);

    sm.on('user_status_response', (data) {
      if (data is Map && mounted) {
        final expertData = data[widget.otherUserId];
        if (expertData is Map) {
          final status = (expertData['status'] ?? '').toString().toLowerCase();
          final online = expertData['isOnline'] == true || status == 'online' || status == 'available';
          setState(() {
            _isExpertOnline = online;
          });
        }
      }
    });

    // Query status immediately
    sm.emit('get_user_status', {'userIds': [widget.otherUserId]});
  }

  @override
  void dispose() {
    _connectionCheckTimer?.cancel();
    _liveSessionTimer?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;

    if (!_isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Cannot send message: You are currently disconnected. Reconnecting..."),
          backgroundColor: AppTheme.errorColor,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    ref.read(chatControllerProvider.notifier).sendMessage(widget.roomId, widget.otherUserId, text);
    _msgCtrl.clear();

    // Scroll to bottom
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        0.0,
        curve: Curves.easeOut,
        duration: const Duration(milliseconds: 300),
      );
    }
  }

  Widget _buildOfflineBanner() {
    if (_isConnected) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppTheme.errorColor.withValues(alpha: 0.15),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: AppTheme.errorColor,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "You are disconnected. Reconnecting to chat...",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.errorColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveSessionHeader(BuildContext context) {
    if (widget.sessionId == null && !widget.embeddedInSession) return const SizedBox.shrink();

    final sessState = ref.watch(consultationControllerProvider);
    final wallet = ref.watch(walletControllerProvider);
    final rate = widget.ratePerMinute ?? sessState.session?.ratePerMinute ?? 15.0;
    final billableMins = _elapsedSeconds > 0 ? ((_elapsedSeconds + 59) ~/ 60) : 0;
    final runningCost = billableMins * rate;

    final currentUser = ref.watch(authControllerProvider).user;
    final isExpert = currentUser?.role != 'user' && currentUser?.role != 'patient';
    final earnings = (runningCost * 0.85);
    final earningRate = (rate * 0.85);

    // Calculate display duration
    final isLowBalance = _remainingAffordableSeconds < 120 && _remainingAffordableSeconds > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                child: Text(
                  widget.otherUserName.isNotEmpty ? widget.otherUserName[0].toUpperCase() : (isExpert ? 'C' : 'E'),
                  style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.otherUserName.isNotEmpty ? widget.otherUserName : (isExpert ? 'Client' : 'Dr. Kiran Patil'),
                      style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFF00D09E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Live Chat • ₹${rate.toStringAsFixed(0)}/min",
                          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF028A6B)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Reverse Countdown Timer for User vs Elapsed Timer for Professional
              if (!isExpert)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isLowBalance ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isLowBalance ? const Color(0xFFEF4444) : const Color(0xFFF59E0B),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.hourglass_bottom_rounded,
                        size: 14,
                        color: isLowBalance ? const Color(0xFFDC2626) : const Color(0xFFD97706),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${_formatDuration(_remainingAffordableSeconds > 0 ? _remainingAffordableSeconds : (sessState.remainingAffordableSeconds > 0 ? sessState.remainingAffordableSeconds : 0))} REMAINING",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isLowBalance ? const Color(0xFFB91C1C) : const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                )
              else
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined, size: 14, color: Color(0xFFD97706)),
                      const SizedBox(width: 4),
                      Text(
                        _formatDuration(_elapsedSeconds),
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
              OutlinedButton(
                onPressed: _isEndingSession || _sessionEnded ? null : () => _showEndChatConfirmation(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: _isEndingSession || _sessionEnded ? Colors.grey.shade400 : AppTheme.errorColor,
                    width: 1.2,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  backgroundColor: _isEndingSession || _sessionEnded ? Colors.grey.shade100 : AppTheme.errorColor.withValues(alpha: 0.05),
                ),
                child: _isEndingSession || _sessionEnded
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 10,
                            height: 10,
                            child: CircularProgressIndicator(strokeWidth: 1.8, color: AppTheme.errorColor),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "Ending...",
                            style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
                          ),
                        ],
                      )
                    : Text(
                        "End Chat",
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.errorColor),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Billing Status Bar with Quick Top-Up Option
          Container(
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
                    Icon(
                      isExpert ? Icons.trending_up_rounded : Icons.currency_rupee_rounded,
                      size: 13,
                      color: isExpert ? const Color(0xFF028A6B) : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      isExpert
                          ? "Projected: +₹${earnings.toStringAsFixed(2)} ($billableMins min)"
                          : "Rate: ₹${rate.toStringAsFixed(0)}/min",
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isExpert ? const Color(0xFF028A6B) : const Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      isExpert ? Icons.verified_rounded : Icons.account_balance_wallet_outlined,
                      size: 12,
                      color: const Color(0xFF028A6B),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      isExpert
                          ? "Net Rate: ₹${earningRate.toStringAsFixed(2)}/min"
                          : "Wallet: ₹${wallet.balance.toStringAsFixed(2)}",
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF028A6B)),
                    ),
                    if (!isExpert) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _openQuickTopUpModal(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00D09E).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "+ ADD MONEY",
                            style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: const Color(0xFF00875A)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openQuickTopUpModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Instant Wallet Top-Up",
                      style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                Text(
                  "Recharge instantly to keep your consultation running without interruption.",
                  style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [50.0, 100.0, 200.0, 500.0].map((amt) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF0FDF4),
                        foregroundColor: const Color(0xFF15803D),
                        side: const BorderSide(color: Color(0xFF86EFAC)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        final res = await ref.read(walletControllerProvider.notifier).createTopUpOrder(amt);
                        if (res != null) {
                          await ref.read(walletControllerProvider.notifier).fetchAll();
                        }
                      },
                      child: Text(
                        "+ ₹${amt.toStringAsFixed(0)}",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLowBalanceBanner() {
    final sessState = ref.watch(consultationControllerProvider);
    final warning = sessState.warningMessage;
    final isCritical = sessState.warningLevel == 'CRITICAL';
    final isLow = sessState.warningLevel == 'LOW';

    if (!isCritical && !isLow && (warning == null || warning.isEmpty)) return const SizedBox.shrink();

    final msg = warning ?? (isCritical ? 'Almost out of balance — top up now!' : 'Low balance — please add money.');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: isCritical ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB),
      child: Row(
        children: [
          Icon(
            isCritical ? Icons.error_outline_rounded : Icons.warning_amber_rounded,
            color: isCritical ? const Color(0xFFDC2626) : const Color(0xFFD97706),
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              msg,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isCritical ? const Color(0xFF991B1B) : const Color(0xFF92400E),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isCritical ? const Color(0xFFDC2626) : const Color(0xFFD97706),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: const Size(60, 28),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => _openQuickTopUpModal(context),
            child: Text(
              "TOP UP",
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showEndChatConfirmation(BuildContext context) {
    final sessState = ref.read(consultationControllerProvider);
    final rate = widget.ratePerMinute ?? sessState.session?.ratePerMinute ?? 15.0;
    final billableMins = _elapsedSeconds > 0 ? ((_elapsedSeconds + 59) ~/ 60) : 0;
    final runningCost = billableMins * rate;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.power_settings_new_rounded, color: AppTheme.errorColor),
            const SizedBox(width: 8),
            Text(
              "End Conversation?",
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Your final bill will be calculated from the server-authoritative consultation duration.",
              style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text("Duration", style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF64748B))),
                      const SizedBox(height: 2),
                      Text(_formatDuration(_elapsedSeconds), style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  Container(width: 1, height: 24, color: const Color(0xFFE2E8F0)),
                  Column(
                    children: [
                      Text("Est. Charge", style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF64748B))),
                      const SizedBox(height: 2),
                      Text("₹${runningCost.toStringAsFixed(2)}", style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryColor)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text("Cancel", style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _isEndingSession || _sessionEnded
                ? null
                : () {
                    final currentSid = widget.sessionId ?? widget.roomId;
                    debugPrint('[END_TRACE][UI_CLICK] timestamp=${DateTime.now().toIso8601String()} sessionId=$currentSid');

                    // 1. Immediately stop local ticking timers (<1ms)
                    _liveSessionTimer?.cancel();
                    _connectionCheckTimer?.cancel();

                    // 2. Set local ending state immediately (<1ms)
                    setState(() {
                      _isEndingSession = true;
                      _sessionEnded = true;
                    });

                    // 3. Dismiss confirmation dialog
                    Navigator.of(ctx).pop();

                    // 4. Trigger socket-first termination dispatch
                    ref.read(consultationControllerProvider.notifier).endConsultation(sessionId: currentSid);
                  },
            child: Text("End Consultation", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showConsultationEndedModal(Map<String, dynamic>? receipt) {
    final currentUser = ref.read(authControllerProvider).user;
    final isExpert = currentUser?.role != 'user' && currentUser?.role != 'patient';

    final durationMin = receipt?['durationMinutes'] ?? ((_elapsedSeconds + 59) ~/ 60);
    final totalAmount = (receipt?['totalAmount'] as num?)?.toDouble() ?? (receipt?['totalCost'] as num?)?.toDouble() ?? 0.0;
    final profAmount = (receipt?['professionalAmount'] as num?)?.toDouble() ?? (receipt?['professionalEarning'] as num?)?.toDouble() ?? (totalAmount * 0.85);
    final commAmount = (receipt?['platformCommission'] as num?)?.toDouble() ?? (totalAmount - profAmount);
    final txId = (receipt != null && receipt['transactionId'] != null)
        ? receipt['transactionId'].toString()
        : (receipt != null && receipt['professionalTransactionId'] != null)
            ? receipt['professionalTransactionId'].toString()
            : 'TX-${DateTime.now().millisecondsSinceEpoch}';
    final dynamic rawBal = receipt != null ? (isExpert ? receipt['expertNewBalance'] : receipt['userNewBalance']) : null;
    final num? newBal = rawBal is num ? rawBal : null;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF00D09E).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: Color(0xFF00D09E), size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                "Consultation Completed",
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 20, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isExpert
                    ? "Your consultation earning has been settled and credited to your wallet."
                    : "Your session has concluded and payment has been settled from your wallet.",
                style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    _buildReceiptRow("Duration", "$durationMin min (${_formatDuration(_elapsedSeconds)})"),
                    const Divider(height: 16),
                    if (isExpert) ...[
                      _buildReceiptRow("Gross Value", "₹${totalAmount.toStringAsFixed(2)}"),
                      const SizedBox(height: 6),
                      _buildReceiptRow("Platform Fee (15%)", "₹${commAmount.toStringAsFixed(2)}"),
                      const Divider(height: 16),
                      _buildReceiptRow("Your Net Earnings", "+₹${profAmount.toStringAsFixed(2)}", isHighlighted: true, color: const Color(0xFF00D09E)),
                    ] else ...[
                      _buildReceiptRow("Rate", "₹${(widget.ratePerMinute ?? 15.0).toStringAsFixed(0)}/min"),
                      const Divider(height: 16),
                      _buildReceiptRow("Total Deducted", "₹${totalAmount.toStringAsFixed(2)}", isHighlighted: true, color: AppTheme.primaryColor),
                    ],
                    if (newBal != null) ...[
                      const Divider(height: 16),
                      _buildReceiptRow("New Wallet Balance", "₹${newBal.toDouble().toStringAsFixed(2)}"),
                    ],
                    const Divider(height: 16),
                    _buildReceiptRow("Transaction Ref", txId, isSmall: true),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isExpert ? const Color(0xFF00D09E) : AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  if (Navigator.canPop(context)) {
                    Navigator.of(context).pop();
                  }
                },
                child: Text(
                  "Done",
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isHighlighted = false, bool isSmall = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: isSmall ? 11 : 13,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
            color: const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: isSmall ? 11 : (isHighlighted ? 15 : 13),
            fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w600,
            color: color ?? const Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDateSeparator(DateTime date) {
    final now = DateTime.now();
    if (_isSameDay(date, now)) return 'TODAY';
    final yesterday = now.subtract(const Duration(days: 1));
    if (_isSameDay(date, yesterday)) return 'YESTERDAY';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatMessageTime(DateTime dt) {
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'pm' : 'am';
    return '$hour:$minute $ampm';
  }

  bool _isMessageFromMe(ChatMessageModel msg, User? currentUser) {
    if (currentUser == null) return false;
    final myIds = <String>{
      if (currentUser.id != null && currentUser.id!.isNotEmpty) currentUser.id!,
      if (currentUser.patientId != null && currentUser.patientId!.isNotEmpty) currentUser.patientId!,
      if (currentUser.psychiatristId != null && currentUser.psychiatristId!.isNotEmpty) currentUser.psychiatristId!,
      if (currentUser.counselorId != null && currentUser.counselorId!.isNotEmpty) currentUser.counselorId!,
    };

    if (myIds.contains(msg.senderId)) return true;

    // Check if otherUserId is specified and matches senderId -> definitely incoming
    if (widget.otherUserId.isNotEmpty && msg.senderId == widget.otherUserId) {
      return false;
    }

    final isUserRole = currentUser.role == 'user' || currentUser.role == 'patient';
    if (msg.senderRole != null && msg.senderRole!.isNotEmpty) {
      final senderIsUserRole = msg.senderRole == 'user' || msg.senderRole == 'patient';
      if (isUserRole == senderIsUserRole) {
        return true;
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatControllerProvider);
    final Set<String> seenIds = {};
    final List<ChatMessageModel> messages = [];
    final candidateRooms = [
      widget.roomId,
      if (widget.sessionId != null && widget.sessionId!.isNotEmpty) widget.sessionId!,
      if (widget.otherUserId.isNotEmpty) widget.otherUserId,
    ];
    for (final r in candidateRooms) {
      final list = state.messagesByRoom[r];
      if (list != null) {
        for (final m in list) {
          final k = getMessageUniqueKey(m);
          if (!seenIds.contains(k)) {
            seenIds.add(k);
            messages.add(m);
          }
        }
      }
    }
    messages.sort((a, b) => b.serverTimestamp.compareTo(a.serverTimestamp));
    final currentUser = ref.watch(authControllerProvider).user;

    // If embedded directly inside ActiveSessionScreen, return just the content column
    if (widget.embeddedInSession) {
      return Material(
        color: const Color(0xFFEFEAE2),
        child: Column(
          children: [
            _buildLiveSessionHeader(context),
            _buildLowBalanceBanner(),
            _buildOfflineBanner(),
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                reverse: true,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  final isMe = _isMessageFromMe(msg, currentUser);
                  final showDateHeader = index == messages.length - 1 || !_isSameDay(msg.serverTimestamp, messages[index + 1].serverTimestamp);

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showDateHeader) _buildDateSeparator(msg.serverTimestamp),
                      _buildMessageBubble(msg, isMe),
                    ],
                  );
                },
              ),
            ),
            _buildInputArea(),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFEFEAE2),
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: Text(
                widget.otherUserName.isNotEmpty ? widget.otherUserName[0].toUpperCase() : '?',
                style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.otherUserName,
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                  ),
                  Text(
                    (_isConnected && _isExpertOnline) ? 'Online' : 'Offline',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: (_isConnected && _isExpertOnline) ? Colors.green : AppTheme.errorColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (widget.sessionId != null && widget.ratePerMinute != null && widget.ratePerMinute! > 0)
            LiveSessionWalletTracker(
              onBalanceDepleted: widget.onBalanceDepleted ?? () {},
            ),
          _buildOfflineBanner(),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isMe = _isMessageFromMe(msg, currentUser);
                final showDateHeader = index == messages.length - 1 || !_isSameDay(msg.serverTimestamp, messages[index + 1].serverTimestamp);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showDateHeader) _buildDateSeparator(msg.serverTimestamp),
                    _buildMessageBubble(msg, isMe),
                  ],
                );
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildDateSeparator(DateTime date) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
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
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel msg, bool isMe) {
    final timeStr = msg.formattedTime;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2.5),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.76,
            minWidth: 72,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFFDCF8C6) : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(10),
                topRight: const Radius.circular(10),
                bottomLeft: isMe ? const Radius.circular(10) : const Radius.circular(2),
                bottomRight: isMe ? const Radius.circular(2) : const Radius.circular(10),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            padding: const EdgeInsets.only(left: 10, right: 10, top: 7, bottom: 5),
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6, bottom: 2),
                  child: Text(
                    msg.text,
                    style: GoogleFonts.inter(
                      color: const Color(0xFF111B21),
                      fontSize: 14.5,
                      height: 1.35,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      timeStr,
                      style: GoogleFonts.inter(
                        fontSize: 10.5,
                        color: const Color(0xFF667781),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 3),
                      if (msg.status == 'sending')
                        const Icon(Icons.access_time_rounded, size: 11, color: Color(0xFF8696A0))
                      else if (msg.status == 'read')
                        const Icon(Icons.done_all_rounded, size: 15, color: Color(0xFF34B7F1))
                      else if (msg.status == 'delivered')
                        const Icon(Icons.done_all_rounded, size: 15, color: Color(0xFF8696A0))
                      else if (msg.status == 'failed')
                        const Icon(Icons.error_outline_rounded, size: 14, color: Colors.redAccent)
                      else
                        const Icon(Icons.check_rounded, size: 14, color: Color(0xFF8696A0)),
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

  Widget _buildInputArea() {
    final isLocked = !_isConnected || _sessionEnded || _isEndingSession;
    final hint = _sessionEnded || _isEndingSession
        ? 'Consultation ended'
        : (_isConnected ? 'Type a message...' : 'Connecting to chat...');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: const Color(0xFFF0F2F5),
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
                    IconButton(
                      icon: const Icon(Icons.sentiment_satisfied_alt_rounded, color: Color(0xFF54656F), size: 22),
                      onPressed: isLocked ? null : () {},
                    ),
                    Expanded(
                      child: TextField(
                        controller: _msgCtrl,
                        maxLines: 4,
                        minLines: 1,
                        decoration: InputDecoration(
                          hintText: hint,
                          hintStyle: GoogleFonts.inter(
                            color: !isLocked ? const Color(0xFF8696A0) : Colors.grey.shade400,
                            fontSize: 14.5,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        enabled: !isLocked,
                        textCapitalization: TextCapitalization.sentences,
                        onSubmitted: (_) => !isLocked ? _sendMessage() : null,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.attach_file_rounded, color: Color(0xFF54656F), size: 22),
                      onPressed: isLocked ? null : () {},
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            CircleAvatar(
              backgroundColor: !isLocked ? const Color(0xFF00A884) : Colors.grey.shade400,
              radius: 21,
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                onPressed: !isLocked ? _sendMessage : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
