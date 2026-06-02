import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'user_dashboard_v2.dart';
import 'chat_list_screen.dart';
import 'appointments_screen.dart';
import 'progress_chart_screen.dart';
import 'wallet_screen_v2.dart';

class PatientShell extends StatefulWidget {
  final int initialIndex;
  const PatientShell({super.key, this.initialIndex = 0});

  @override
  State<PatientShell> createState() => _PatientShellState();
}

class _PatientShellState extends State<PatientShell>
    with SingleTickerProviderStateMixin {
  static const _orange = Color(0xFFFF6B35);
  static const _green = Color(0xFF27AE60);
  static const _textMid = Color(0xFF5A6B7A);

  late int _index;

  // Unread counts — update these from real state/provider later
  static const _chatUnread = 3;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void switchTab(int i) => setState(() => _index = i);

  // ─── Nav items config ─────────────────────────────────────────────────────

  static const _items = [
    _NavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _NavItem(
      label: 'Chat',
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      badge: _chatUnread,
    ),
    _NavItem(
      label: 'Sessions',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
    ),
    _NavItem(
      label: 'Progress',
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart_rounded,
    ),
    _NavItem(
      label: 'Wallet',
      icon: Icons.account_balance_wallet_outlined,
      activeIcon: Icons.account_balance_wallet_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          UserDashboardV2(),
          ChatListScreen(),
          AppointmentsScreen(),
          ProgressChartScreen(),
          WalletScreenV2(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ─── Shared Bottom Navigation Bar ─────────────────────────────────────────

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, _buildNavItem),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int i) {
    final item = _items[i];
    final selected = _index == i;

    return GestureDetector(
      onTap: () => setState(() => _index = i),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? _orange.withValues(alpha: 0.10) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon with badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    selected ? item.activeIcon : item.icon,
                    key: ValueKey(selected),
                    color: selected ? _orange : _textMid,
                    size: 24,
                  ),
                ),
                // Green unread badge
                if ((item.badge ?? 0) > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: _green,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${item.badge}',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            // Label
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.w500,
                color: selected ? _orange : _textMid,
              ),
              child: Text(item.label),
            ),
            // Active indicator dot
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: selected ? 18 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: _orange,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Nav Item Config ──────────────────────────────────────────────────────────

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int? badge;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badge,
  });
}
