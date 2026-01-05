import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/theme_config.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/profile_card.dart';
import '../../widgets/session_card.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/appointment_card.dart';
import '../../widgets/doctor_card.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  bool _isDrawerOpen = false;
  int _selectedTab = 0;
  double _walletBalance = 1250.50;

  final List<String> _tabs = [
    'Dashboard',
    'Doctors',
    'Appointments',
    'Chat',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      drawer: AppSidebar(
        items: _buildSidebarItems(),
        onClose: () => setState(() => _isDrawerOpen = false),
      ),
      appBar: AppHeader(
        title: _tabs[_selectedTab],
        walletBalance: _walletBalance,
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Text('Settings'),
                onTap: () {
                  // Navigate to settings
                },
              ),
              PopupMenuItem(
                child: const Text('Logout'),
                onTap: () {
                  authProvider.logout();
                  Navigator.of(context).pushReplacementNamed('/login');
                },
              ),
            ],
          ),
        ],
      ),
      body: _buildTabContent(),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildDashboard();
      case 1:
        return _buildDoctorsTab();
      case 2:
        return _buildAppointmentsTab();
      case 3:
        return _buildChatsTab();
      case 4:
        return _buildProfileTab();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Card
          ProfileCard(
            user: currentUser,
            onEditTap: () => setState(() => _selectedTab = 4),
            onSettingsTap: () {
              // Navigate to settings
            },
          ),
          const SizedBox(height: 20),
          // Session Summary
          SessionSummaryCard(
            summary:
                'You are making great progress! Continue with your recommended activities and medications.',
            scores: [
              AssessmentScore(label: 'Depression', severity: 'Mild'),
              AssessmentScore(label: 'Anxiety', severity: 'Moderate'),
              AssessmentScore(label: 'Stress', severity: 'Mild'),
            ],
            activities: [
              'Daily Mindfulness Meditation - 10 mins',
              'Gratitude Journaling - 3 times/week',
              'Weekly Counseling Sessions',
            ],
            medications: [
              'Sertraline 50mg - Morning',
              'Melatonin 3mg - Before Sleep (Optional)',
            ],
          ),
          const SizedBox(height: 20),
          // Quick Actions
          _buildQuickActions(),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.calendar_today,
                  label: 'Book Appointment',
                  color: Colors.blue,
                  onTap: () => setState(() => _selectedTab = 2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.chat,
                  label: 'Chat',
                  color: Colors.green,
                  onTap: () => setState(() => _selectedTab = 3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.medical_information,
                  label: 'Medications',
                  color: Colors.orange,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.history,
                  label: 'History',
                  color: Colors.purple,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorsTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => DoctorCard(
        name: 'Dr. ${['Smith', 'Johnson', 'Williams', 'Brown'][index]}',
        specialization: ['Psychiatrist', 'Therapist', 'Counselor', 'Psychologist'][index],
        rating: 4.5 + index * 0.1,
        reviews: 150 + index * 20,
        fee: 500.0 + index * 50,
        onBookTap: () {
          // Show booking dialog
          _showBookingDialog(context, 'Dr. ${['Smith', 'Johnson', 'Williams', 'Brown'][index]}');
        },
      ),
    );
  }

  Widget _buildAppointmentsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppointmentCard(
          doctorName: 'Dr. Smith',
          specialization: 'Psychiatrist',
          date: '2025-01-15',
          time: '10:30 AM',
          fee: 500,
          status: 'Scheduled',
          onViewTap: () {},
          onCancelTap: () {},
          onRescheduleTap: () {},
        ),
        const SizedBox(height: 12),
        AppointmentCard(
          doctorName: 'Dr. Johnson',
          specialization: 'Therapist',
          date: '2025-01-20',
          time: '02:00 PM',
          fee: 550,
          status: 'Scheduled',
          onViewTap: () {},
          onCancelTap: () {},
          onRescheduleTap: () {},
        ),
        const SizedBox(height: 12),
        AppointmentCard(
          doctorName: 'Dr. Williams',
          specialization: 'Counselor',
          date: '2025-01-10',
          time: '03:30 PM',
          fee: 450,
          status: 'Completed',
        ),
      ],
    );
  }

  Widget _buildChatsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildChatItem('Dr. Smith', 'Hello, how are you feeling today?', true),
        const SizedBox(height: 8),
        _buildChatItem('Dr. Johnson', 'Your prescription has been updated', false),
        const SizedBox(height: 8),
        _buildChatItem('Dr. Williams', 'See you tomorrow!', true),
      ],
    );
  }

  Widget _buildChatItem(String name, String lastMessage, bool unread) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[300],
          ),
          child: const Icon(Icons.person),
        ),
        title: Text(name),
        subtitle: Text(lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: unread
            ? Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.blue,
                ),
              )
            : null,
        onTap: () {
          // Navigate to chat detail
        },
      ),
    );
  }

  Widget _buildProfileTab() {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ProfileCard(
            user: currentUser,
            onEditTap: () {
              // Navigate to edit profile
            },
            onSettingsTap: () {
              // Navigate to settings
            },
          ),
          const SizedBox(height: 20),
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Account Settings',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: const Text('Notifications'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.security),
                  title: const Text('Privacy & Security'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.help),
                  title: const Text('Help & Support'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('About'),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<SidebarItem> _buildSidebarItems() {
    return [
      SidebarItem(
        label: 'Dashboard',
        icon: Icons.dashboard,
        isActive: _selectedTab == 0,
        onTap: () {
          setState(() => _selectedTab = 0);
          Navigator.pop(context);
        },
      ),
      SidebarItem(
        label: 'Doctors',
        icon: Icons.person_outline,
        isActive: _selectedTab == 1,
        onTap: () {
          setState(() => _selectedTab = 1);
          Navigator.pop(context);
        },
      ),
      SidebarItem(
        label: 'Appointments',
        icon: Icons.calendar_today,
        isActive: _selectedTab == 2,
        onTap: () {
          setState(() => _selectedTab = 2);
          Navigator.pop(context);
        },
      ),
      SidebarItem(
        label: 'Chat',
        icon: Icons.chat,
        isActive: _selectedTab == 3,
        onTap: () {
          setState(() => _selectedTab = 3);
          Navigator.pop(context);
        },
      ),
      SidebarItem(
        label: 'Profile',
        icon: Icons.person,
        isActive: _selectedTab == 4,
        onTap: () {
          setState(() => _selectedTab = 4);
          Navigator.pop(context);
        },
      ),
    ];
  }

  void _showBookingDialog(BuildContext context, String doctorName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Book Appointment with $doctorName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (date != null && mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Appointment booked successfully')),
                  );
                }
              },
              child: const Text('Select Date'),
            ),
          ],
        ),
      ),
    );
  }
}
