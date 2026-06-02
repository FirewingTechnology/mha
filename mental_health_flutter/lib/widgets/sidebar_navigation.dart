import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme_config.dart';
import '../config/naming_config.dart';
import '../screens/patient/user_dashboard_v2.dart';
import '../screens/patient/doctor_specialties_screen.dart';
import '../screens/patient/wallet_screen_v2.dart';
import '../screens/patient/user_profile_v2.dart';
import '../screens/patient/availability_mode_screen.dart';
import '../screens/patient/wellness_tracking_screen.dart';
import '../screens/patient/progress_chart_screen.dart';
import '../screens/patient/doctor_rating_screen.dart';
import '../screens/provider/provider_shell.dart';

/// Main Navigation Sidebar for User
class UserSidebar extends StatefulWidget {
  const UserSidebar({super.key});

  @override
  State<UserSidebar> createState() => _UserSidebarState();
}

class _UserSidebarState extends State<UserSidebar> {
  int _selectedIndex = 0;

  final List<NavigationItem> userMenuItems = [
    NavigationItem(
      label: 'Home',
      icon: Icons.home_rounded,
      color: ThemeConfig.primaryColor,
      route: const UserDashboardV2(),
    ),
    NavigationItem(
      label: 'Call',
      icon: Icons.call,
      color: const Color(0xFF2F8F9D),
      route: const UserDashboardV2(), // Replace with call history screen
    ),
    NavigationItem(
      label: 'Text/Chat',
      icon: Icons.chat_bubble,
      color: const Color(0xFFE6B566),
      route: const UserDashboardV2(), // Replace with chat list screen
    ),
    NavigationItem(
      label: 'Video Call',
      icon: Icons.videocam,
      color: const Color(0xFFB8A9C9),
      route: const UserDashboardV2(), // Replace with video call history screen
    ),
    NavigationItem(
      label: 'Book Session',
      icon: Icons.calendar_today,
      color: const Color(0xFF5BA6B8),
      route: const DoctorSpecialtiesScreen(),
    ),
  ];

  final List<NavigationItem> analysisMenuItems = [
    NavigationItem(
      label: 'Previous Diagnosis',
      icon: Icons.history,
      color: ThemeConfig.primaryColor,
      route: const UserDashboardV2(),
    ),
    NavigationItem(
      label: 'Prescription',
      icon: Icons.description,
      color: const Color(0xFFE6B566),
      route: const UserDashboardV2(),
    ),
    NavigationItem(
      label: 'Daily Activity Report',
      icon: Icons.activity_tracker_rounded,
      color: const Color(0xFFB8A9C9),
      route: const UserDashboardV2(),
    ),
    NavigationItem(
      label: 'Questions',
      icon: Icons.help_outline,
      color: const Color(0xFF5BA6B8),
      route: const UserDashboardV2(),
    ),
  ];

  final List<NavigationItem> trackingMenuItems = [
    NavigationItem(
      label: 'Wellness Tracking',
      icon: Icons.health_and_safety,
      color: Colors.purple,
      route: const WellnessTrackingScreen(),
    ),
    NavigationItem(
      label: 'Progress Charts',
      icon: Icons.trending_up,
      color: Colors.deepOrange,
      route: const ProgressChartScreen(),
    ),
    NavigationItem(
      label: 'Rate Doctor',
      icon: Icons.star,
      color: Colors.amber,
      route: const DoctorRatingScreen(),
    ),
  ];

  final List<NavigationItem> otherMenuItems = [
    NavigationItem(
      label: NamingConfig.wallet,
      icon: Icons.wallet,
      color: ThemeConfig.primaryColor,
      route: const WalletScreenV2(),
    ),
    NavigationItem(
      label: 'Profile',
      icon: Icons.person,
      color: const Color(0xFFB8A9C9),
      route: const UserProfileV2(),
    ),
    NavigationItem(
      label: 'Availability',
      icon: Icons.check_circle,
      color: Colors.green,
      route: const AvailabilityModeScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Sidebar
        Container(
          width: 280,
          color: Colors.white,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ThemeConfig.primaryColor,
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MHA',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mental Health Academy',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                // Navigation Items
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader('Navigation'),
                      const SizedBox(height: 12),
                      ...userMenuItems
                          .asMap()
                          .entries
                          .map((entry) =>
                              _buildMenuItem(entry.key, entry.value))
                          .toList(),
                      const SizedBox(height: 24),
                      _buildSectionHeader('Analysis'),
                      const SizedBox(height: 12),
                      ...analysisMenuItems
                          .asMap()
                          .entries
                          .map((entry) =>
                              _buildMenuItem(
                                  userMenuItems.length + entry.key,
                                  entry.value))
                          .toList(),
                      const SizedBox(height: 24),
                      _buildSectionHeader('Tracking'),
                      const SizedBox(height: 12),
                      ...trackingMenuItems
                          .asMap()
                          .entries
                          .map((entry) =>
                              _buildMenuItem(
                                  userMenuItems.length +
                                      analysisMenuItems.length +
                                      entry.key,
                                  entry.value))
                          .toList(),
                      const SizedBox(height: 24),
                      _buildSectionHeader('Other'),
                      const SizedBox(height: 12),
                      ...otherMenuItems
                          .asMap()
                          .entries
                          .map((entry) =>
                              _buildMenuItem(
                                  userMenuItems.length +
                                      analysisMenuItems.length +
                                      trackingMenuItems.length +
                                      entry.key,
                                  entry.value))
                          .toList(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Main Content Area
        Expanded(
          child: _getScreenForIndex(_selectedIndex),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: ThemeConfig.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildMenuItem(int index, NavigationItem item) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? item.color.withValues(alpha: 0.15) : null,
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: item.color, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              item.icon,
              color: item.color,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              item.label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? item.color
                    : ThemeConfig.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getScreenForIndex(int index) {
    List<NavigationItem> allItems = [
      ...userMenuItems,
      ...analysisMenuItems,
      ...trackingMenuItems,
      ...otherMenuItems,
    ];

    if (index < allItems.length) {
      return allItems[index].route;
    }

    return const UserDashboardV2();
  }
}

/// Doctor Navigation Sidebar
class DoctorSidebar extends StatefulWidget {
  const DoctorSidebar({super.key});

  @override
  State<DoctorSidebar> createState() => _DoctorSidebarState();
}

class _DoctorSidebarState extends State<DoctorSidebar> {
  int _selectedIndex = 0;

  final List<NavigationItem> doctorMenuItems = [
    NavigationItem(
      label: 'Dashboard',
      icon: Icons.dashboard,
      color: ThemeConfig.primaryColor,
      route: ProviderShell(role: 'psychiatrist'),
    ),
    NavigationItem(
      label: NamingConfig.support,
      icon: Icons.support_agent,
      color: const Color(0xFFE6B566),
      route: ProviderShell(role: 'psychiatrist'),
    ),
    NavigationItem(
      label: 'Patients',
      icon: Icons.people,
      color: const Color(0xFFB8A9C9),
      route: ProviderShell(role: 'psychiatrist'),
    ),
    NavigationItem(
      label: 'Status',
      icon: Icons.circle_notifications,
      color: Colors.teal,
      route: ProviderShell(role: 'psychiatrist'),
    ),
    NavigationItem(
      label: 'Availability',
      icon: Icons.check_circle,
      color: Colors.green,
      route: const AvailabilityModeScreen(),
    ),
    NavigationItem(
      label: 'Profile',
      icon: Icons.person,
      color: const Color(0xFF5BA6B8),
      route: const UserProfileV2(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Sidebar
        Container(
          width: 280,
          color: Colors.white,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ThemeConfig.primaryColor,
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MHA',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${NamingConfig.roleDoctor} Portal',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                // Navigation Items
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...doctorMenuItems
                          .asMap()
                          .entries
                          .map((entry) =>
                              _buildMenuItem(entry.key, entry.value))
                          .toList(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Main Content Area
        Expanded(
          child: _getScreenForIndex(_selectedIndex),
        ),
      ],
    );
  }

  Widget _buildMenuItem(int index, NavigationItem item) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? item.color.withValues(alpha: 0.15) : null,
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: item.color, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              item.icon,
              color: item.color,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              item.label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? item.color
                    : ThemeConfig.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getScreenForIndex(int index) {
    if (index < doctorMenuItems.length) {
      return doctorMenuItems[index].route;
    }

    return ProviderShell(role: 'psychiatrist');
  }
}

/// Navigation Item Model
class NavigationItem {
  final String label;
  final IconData icon;
  final Color color;
  final Widget route;

  NavigationItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.route,
  });
}
