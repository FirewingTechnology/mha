import 'package:flutter/material.dart';
import '../../features/expert_dashboard/presentation/pages/expert_dashboard_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'provider_clients_screen.dart';
import 'provider_earnings_screen.dart';

const _orange = Color(0xFFFF6B35);
const _green = Color(0xFF27AE60);

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _NavItem(this.label, this.icon, this.activeIcon);
}

class ProviderShell extends StatefulWidget {
  final String role;
  const ProviderShell({super.key, required this.role});

  @override
  State<ProviderShell> createState() => _ProviderShellState();
}

class _ProviderShellState extends State<ProviderShell> {
  int _idx = 0;

  List<_NavItem> get _tabs {
    switch (widget.role) {
      case 'psychiatrist':
        return const [
          _NavItem('Home', Icons.home_outlined, Icons.home_rounded),
          _NavItem('Patients', Icons.people_outline, Icons.people_rounded),
          _NavItem('Schedule', Icons.calendar_today_outlined, Icons.calendar_today_rounded),
          _NavItem('Earnings', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded),
          _NavItem('Profile', Icons.person_outline, Icons.person_rounded),
        ];
      case 'counselor':
        return const [
          _NavItem('Home', Icons.home_outlined, Icons.home_rounded),
          _NavItem('Clients', Icons.people_outline, Icons.people_rounded),
          _NavItem('Sessions', Icons.event_outlined, Icons.event_rounded),
          _NavItem('Earnings', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded),
          _NavItem('Profile', Icons.person_outline, Icons.person_rounded),
        ];
      case 'mentor':
        return const [
          _NavItem('Home', Icons.home_outlined, Icons.home_rounded),
          _NavItem('Mentees', Icons.people_outline, Icons.people_rounded),
          _NavItem('Sessions', Icons.event_outlined, Icons.event_rounded),
          _NavItem('Earnings', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded),
          _NavItem('Profile', Icons.person_outline, Icons.person_rounded),
        ];
      case 'business_coach':
        return const [
          _NavItem('Home', Icons.home_outlined, Icons.home_rounded),
          _NavItem('Clients', Icons.people_outline, Icons.people_rounded),
          _NavItem('Sessions', Icons.event_outlined, Icons.event_rounded),
          _NavItem('Earnings', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded),
          _NavItem('Profile', Icons.person_outline, Icons.person_rounded),
        ];
      case 'buddy':
        return const [
          _NavItem('Home', Icons.home_outlined, Icons.home_rounded),
          _NavItem('Connections', Icons.favorite_border_rounded, Icons.favorite_rounded),
          _NavItem('Sessions', Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded),
          _NavItem('Earnings', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded),
          _NavItem('Profile', Icons.person_outline, Icons.person_rounded),
        ];
      default:
        return const [
          _NavItem('Home', Icons.home_outlined, Icons.home_rounded),
          _NavItem('Clients', Icons.people_outline, Icons.people_rounded),
          _NavItem('Schedule', Icons.calendar_today_outlined, Icons.calendar_today_rounded),
          _NavItem('Earnings', Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded),
          _NavItem('Profile', Icons.person_outline, Icons.person_rounded),
        ];
    }
  }

  List<Widget> get _screens => [
    _homeScreen(),
    ProviderClientsScreen(role: widget.role),
    ProviderScheduleScreen(role: widget.role),
    ProviderEarningsScreen(role: widget.role),
    const ProfileScreen(),
  ];

  Widget _homeScreen() {
    switch (widget.role) {
      case 'psychiatrist': return PsychiatristHome(onTabSwitch: (i) => setState(() => _idx = i));
      case 'counselor':    return CounselorHome(onTabSwitch: (i) => setState(() => _idx = i));
      case 'mentor':       return CounselorHome(onTabSwitch: (i) => setState(() => _idx = i)); // Use CounselorHome as generic professional home
      case 'business_coach': return BusinessCoachHome(onTabSwitch: (i) => setState(() => _idx = i));
      case 'buddy':        return BuddyHome(onTabSwitch: (i) => setState(() => _idx = i));
      default:             return PsychiatristHome(onTabSwitch: (i) => setState(() => _idx = i));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;
    return Scaffold(
      body: IndexedStack(index: _idx, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: List.generate(tabs.length, (i) => _buildNavItem(i, tabs[i])),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int i, _NavItem item) {
    final active = _idx == i;
    final color = widget.role == 'buddy' ? _green : _orange;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _idx = i),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: active ? color.withValues(alpha: 0.12) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(active ? item.activeIcon : item.icon, size: 22, color: active ? color : const Color(0xFF9EA8B8)),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: GoogleFonts.inter(fontSize: 10, fontWeight: active ? FontWeight.w700 : FontWeight.w400, color: active ? color : const Color(0xFF9EA8B8)),
            ),
          ],
        ),
      ),
    );
  }
}

class ProviderScheduleScreen extends StatelessWidget {
  final String role;
  const ProviderScheduleScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      body: Center(child: Text('Schedule Screen for $role')),
    );
  }
}

class PsychiatristHome extends StatelessWidget {
  final Function(int) onTabSwitch;
  const PsychiatristHome({super.key, required this.onTabSwitch});

  @override
  Widget build(BuildContext context) {
    return ExpertDashboardScreen(onTabSwitch: onTabSwitch);
  }
}

class CounselorHome extends StatelessWidget {
  final Function(int) onTabSwitch;
  const CounselorHome({super.key, required this.onTabSwitch});

  @override
  Widget build(BuildContext context) {
    return ExpertDashboardScreen(onTabSwitch: onTabSwitch);
  }
}

class BusinessCoachHome extends StatelessWidget {
  final Function(int) onTabSwitch;
  const BusinessCoachHome({super.key, required this.onTabSwitch});

  @override
  Widget build(BuildContext context) {
    return ExpertDashboardScreen(onTabSwitch: onTabSwitch);
  }
}

class BuddyHome extends StatelessWidget {
  final Function(int) onTabSwitch;
  const BuddyHome({super.key, required this.onTabSwitch});

  @override
  Widget build(BuildContext context) {
    return ExpertDashboardScreen(onTabSwitch: onTabSwitch);
  }
}
