import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/design_tokens.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/discover/presentation/pages/discover_screen.dart';
import '../../features/community/presentation/pages/community_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import '../../features/ai_companion/presentation/pages/ai_companion_screen.dart';

class PatientShell extends StatefulWidget {
  final int initialIndex;
  const PatientShell({super.key, this.initialIndex = 0});

  @override
  State<PatientShell> createState() => _PatientShellState();
}

class _PatientShellState extends State<PatientShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  static const _items = [
    _NavItem(label: 'Home', icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
    _NavItem(label: 'AI Chat', icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome_rounded),
    _NavItem(label: 'Connect', icon: Icons.connect_without_contact_rounded, activeIcon: Icons.connect_without_contact_rounded, isCenter: true),
    _NavItem(label: 'Community', icon: Icons.people_outline_rounded, activeIcon: Icons.people_rounded),
    _NavItem(label: 'Profile', icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          AICompanionScreen(),
          DiscoverScreen(),
          CommunityScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(NivaraRadii.xl),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: NivaraColors.surface.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(NivaraRadii.xl),
                border: Border.all(color: NivaraColors.border, width: 1.2),
                boxShadow: NivaraShadows.elevated,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_items.length, _buildNavItem),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int i) {
    final item = _items[i];
    final selected = _index == i;

    if (item.isCenter) {
      return GestureDetector(
        onTap: () => setState(() => _index = i),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? NivaraColors.primary : NivaraColors.accent,
                boxShadow: [
                  BoxShadow(
                    color: (selected ? NivaraColors.primary : NivaraColors.accent).withValues(alpha: 0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(item.activeIcon, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              style: NivaraTypography.caption(
                color: selected ? NivaraColors.primary : NivaraColors.textPrimary,
              ).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => setState(() => _index = i),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? NivaraColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(NivaraRadii.md),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? item.activeIcon : item.icon,
              color: selected ? NivaraColors.primary : NivaraColors.textSecondary,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              style: NivaraTypography.caption(
                color: selected ? NivaraColors.primary : NivaraColors.textSecondary,
              ).copyWith(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isCenter;
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.isCenter = false,
  });
}
