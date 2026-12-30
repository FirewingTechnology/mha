import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/nivara_ui.dart';
import '../../core/network/api_client.dart';
import '../../features/expert_dashboard/presentation/pages/expert_dashboard_screen.dart';
import '../../features/profile/presentation/pages/profile_screen.dart';
import 'provider_clients_screen.dart';
import 'provider_earnings_screen.dart';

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
      case 'psychiatrist':
        return PsychiatristHome(onTabSwitch: (i) => setState(() => _idx = i));
      case 'counselor':
        return CounselorHome(onTabSwitch: (i) => setState(() => _idx = i));
      case 'mentor':
        return CounselorHome(onTabSwitch: (i) => setState(() => _idx = i));
      case 'business_coach':
        return BusinessCoachHome(onTabSwitch: (i) => setState(() => _idx = i));
      case 'buddy':
        return BuddyHome(onTabSwitch: (i) => setState(() => _idx = i));
      default:
        return PsychiatristHome(onTabSwitch: (i) => setState(() => _idx = i));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;
    return Scaffold(
      body: IndexedStack(index: _idx, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: NivaraColors.surface,
          border: Border(top: BorderSide(color: NivaraColors.border)),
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
    const color = NivaraColors.primary;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _idx = i),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: active ? NivaraColors.primaryLight : Colors.transparent,
                borderRadius: BorderRadius.circular(NivaraRadii.pill),
              ),
              child: Icon(
                active ? item.activeIcon : item.icon,
                size: 22,
                color: active ? color : NivaraColors.textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NivaraTypography.caption(
                color: active ? color : NivaraColors.textMuted,
              ).copyWith(
                fontSize: 10,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProviderScheduleScreen extends StatefulWidget {
  final String role;
  const ProviderScheduleScreen({super.key, required this.role});

  @override
  State<ProviderScheduleScreen> createState() => _ProviderScheduleScreenState();
}

class _ProviderScheduleScreenState extends State<ProviderScheduleScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.week;
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _appointments = [];

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiClient().dio.get('/appointments');
      final raw = res.data['data'] ?? res.data['appointments'] ?? res.data;
      if (raw is List) {
        _appointments = raw.whereType<Map<String, dynamic>>().toList();
      } else {
        _appointments = [];
      }
    } catch (e) {
      _error = 'Unable to load schedule right now.';
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NivaraColors.background,
      appBar: AppBar(
        backgroundColor: NivaraColors.surface,
        elevation: 0,
        title: Text('Schedule', style: NivaraTypography.h2()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: NivaraColors.primary),
            onPressed: _loadAppointments,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: NivaraColors.primary,
        onRefresh: _loadAppointments,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            NivaraCard(
              padding: const EdgeInsets.all(12),
              child: TableCalendar(
                firstDay: DateTime.utc(2024, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                },
                onFormatChanged: (format) {
                  setState(() => _calendarFormat = format);
                },
                calendarStyle: const CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: NivaraColors.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: NivaraColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: TextStyle(
                    color: NivaraColors.primaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                headerStyle: HeaderStyle(
                  titleTextStyle: NivaraTypography.h3(),
                  formatButtonTextStyle: NivaraTypography.caption(color: NivaraColors.primary),
                  formatButtonDecoration: BoxDecoration(
                    border: Border.all(color: NivaraColors.border),
                    borderRadius: BorderRadius.circular(NivaraRadii.pill),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            NivaraSectionHeader(
              title: 'Appointments',
              subtitle: 'Booked consultations for your ${widget.role.replaceAll('_', ' ')} schedule',
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: NivaraLoadingState(message: 'Loading schedule...'),
              )
            else if (_error != null)
              NivaraErrorState(message: _error!, onRetry: _loadAppointments)
            else if (_appointments.isEmpty)
              const NivaraEmptyState(
                icon: Icons.calendar_today_outlined,
                title: 'No appointments scheduled',
                message: 'When clients book a consultation with you, it will appear here.',
              )
            else
              ..._appointments.map((apt) {
                final clientName = (apt['patientName'] ?? apt['userName'] ?? 'Client').toString();
                final time = (apt['scheduledTime'] ?? apt['date'] ?? apt['createdAt'] ?? '').toString();
                final status = (apt['status'] ?? 'scheduled').toString();
                final mode = (apt['type'] ?? apt['consultationType'] ?? 'video').toString();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: NivaraCard(
                    child: Row(
                      children: [
                        NivaraAvatar(name: clientName, size: 46),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(clientName, style: NivaraTypography.h3()),
                              const SizedBox(height: 4),
                              Text(
                                '${mode.toUpperCase()} • $time',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: NivaraTypography.bodySmall(),
                              ),
                            ],
                          ),
                        ),
                        NivaraStatusBadge.teal(status.toUpperCase()),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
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
