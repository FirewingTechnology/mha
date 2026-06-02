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
import '../../services/appointment_service.dart';
import '../../services/payment_service.dart';
import '../../services/chat_service.dart';
import '../../services/enhanced_chat_service.dart';
import '../../models/appointment_model.dart';
import '../../models/user_model.dart';
import '../../models/chat_model.dart';
import '../chat/enhanced_chat_detail_screen.dart';
import '../chat/chat_requests_screen.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  bool _isDrawerOpen = false;
  int _selectedTab = 0;
  double _walletBalance = 0.0;
  bool _isLoadingWallet = true;
  bool _isLoadingAppointments = true;
  bool _isLoadingDoctors = true;
  bool _isLoadingChats = true;
  int _pendingChatRequests = 0;
  
  List<Appointment> _appointments = [];
  List<Doctor> _doctors = [];
  List<ChatRoom> _chatRooms = [];
  
  final AppointmentService _appointmentService = AppointmentService();
  final PaymentService _paymentService = PaymentService();
  final ChatService _chatService = ChatService();
  late EnhancedChatService _enhancedChatService;

  final List<String> _tabs = [
    'Dashboard',
    'Doctors',
    'Appointments',
    'Chat',
    'Profile',
  ];
  
  @override
  void initState() {
    super.initState();
    _initializeChat();
    _loadData();
  }
  
  void _initializeChat() {
    final authProvider = context.read<AuthProvider>();
    _enhancedChatService = EnhancedChatService(
      userId: authProvider.user?.id ?? '',
      userName: authProvider.user?.name ?? '',
      userToken: authProvider.token ?? '',
    );
    
    // Listen for chat requests
    _enhancedChatService.onChatRequest((request) {
      if (mounted) {
        setState(() => _pendingChatRequests++);
      }
    });
  }
  
  Future<void> _loadData() async {
    await Future.wait([
      _loadWallet(),
      _loadAppointments(),
      _loadDoctors(),
      _loadChatRooms(),
    ]);
  }
  
  Future<void> _loadWallet() async {
    try {
      final wallet = await _paymentService.getWallet();
      if (mounted) {
        setState(() {
          _walletBalance = wallet?.balance ?? 0.0;
          _isLoadingWallet = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingWallet = false);
      }
    }
  }
  
  Future<void> _loadAppointments() async {
    try {
      final appointments = await _appointmentService.getAppointments();
      if (mounted) {
        setState(() {
          _appointments = appointments;
          _isLoadingAppointments = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingAppointments = false);
      }
    }
  }
  
  Future<void> _loadDoctors() async {
    try {
      final doctors = await _appointmentService.getDoctors();
      if (mounted) {
        setState(() {
          _doctors = doctors;
          _isLoadingDoctors = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingDoctors = false);
      }
    }
  }
  
  Future<void> _loadChatRooms() async {
    try {
      final chatRooms = await _chatService.getChatRooms();
      if (mounted) {
        setState(() {
          _chatRooms = chatRooms;
          _isLoadingChats = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingChats = false);
      }
    }
  }

  @override
  void dispose() {
    _enhancedChatService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        drawer: AppSidebar(
          items: _buildSidebarItems(),
          onClose: () => setState(() => _isDrawerOpen = false),
        ),
        appBar: AppHeader(
          title: 'Home',
          walletBalance: _walletBalance,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              tooltip: 'Logout',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          authProvider.logout();
                          Navigator.of(context).pushReplacementNamed('/login');
                        },
                        child: const Text('Logout', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
            PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: const Text('Settings'),
                  onTap: () {
                    // Navigate to settings
                  },
                ),
              ],
            ),
          ],
        ),
        body: _buildTabContent(),
        bottomNavigationBar: _buildBottomNavigation(),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedTab > 4 ? 0 : _selectedTab,
        onTap: (index) => setState(() => _selectedTab = index),
        backgroundColor: Colors.white,
        selectedItemColor: ThemeConfig.primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Doctors',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Appointments',
          ),
          BottomNavigationBarItem(
            icon: _pendingChatRequests > 0
                ? Stack(
                    children: [
                      const Icon(Icons.chat),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            _pendingChatRequests.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  )
                : const Icon(Icons.chat),
            label: 'Chat',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            label: 'Profile',
          ),
        ],
      ),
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
      case 5:
        return _buildMeditateTab();
      case 6:
        return _buildMotionTab();
      case 7:
        return _buildSelfTalkTab();
      case 8:
        return _buildMoodTrackerTab();
      case 9:
        return _buildCounselorsTab();
      case 10:
        return _buildGamesTab();
      case 11:
        return _buildMedicinesTab();
      case 12:
        return _buildPrescriptionsTab();
      case 13:
        return _buildCallHistoryTab();
      case 14:
        return _buildWalletTab();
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
    if (_isLoadingDoctors) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_doctors.isEmpty) {
      return const Center(
        child: Text('No doctors available'),
      );
    }
    
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _doctors.length,
      itemBuilder: (context, index) {
        final doctor = _doctors[index];
        return DoctorCard(
          doctor: doctor,
          onBookTap: () {
            final docName = doctor.user?.fullName ?? 'Dr. Unknown';
            _showBookingDialog(context, docName);
          },
        );
      },
    );
  }

  Widget _buildAppointmentsTab() {
    if (_isLoadingAppointments) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_appointments.isEmpty) {
      return const Center(
        child: Text('No appointments scheduled'),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _appointments.length,
      itemBuilder: (context, index) {
        final appointment = _appointments[index];
        final doctorName = appointment.doctor?.user?.fullName ?? 'Dr. Unknown';
        
        return AppointmentCard(
          doctorName: doctorName,
          specialization: appointment.doctor?.specialization ?? 'Specialist',
          date: appointment.scheduledAt.toString().split(' ')[0],
          time: '${appointment.scheduledAt.hour}:${appointment.scheduledAt.minute.toString().padLeft(2, '0')}',
          fee: (appointment.fee?.toInt() ?? 500).toDouble(),
          status: appointment.status,
          onViewTap: () {},
          onCancelTap: () {},
          onRescheduleTap: () {},
        );
      },
    );
  }

  Widget _buildChatsTab() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            color: Colors.grey[100],
            child: TabBar(
              tabs: [
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.chat_bubble),
                      const SizedBox(width: 8),
                      const Text('Messages'),
                      if (_chatRooms.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: ThemeConfig.primaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _chatRooms.length.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.mail),
                      const SizedBox(width: 8),
                      const Text('Requests'),
                      if (_pendingChatRequests > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _pendingChatRequests.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildChatMessagesList(),
                ChatRequestsScreen(chatService: _enhancedChatService),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatMessagesList() {
    if (_isLoadingChats) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (_chatRooms.isEmpty) {
      return const Center(
        child: Text('No active chats'),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _chatRooms.length,
      itemBuilder: (context, index) {
        final chatRoom = _chatRooms[index];
        // Get the name of the first participant (not the current user)
        final participantName = chatRoom.participants?.isNotEmpty == true
            ? chatRoom.participants!.first.fullName ?? 'Unknown'
            : 'Unknown';
        
        return _buildChatItem(
          participantName,
          chatRoom.lastMessage ?? 'No messages yet',
          chatRoom.unreadCount > 0,
        );
      },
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
        label: 'Counselors',
        icon: Icons.people_outline,
        isActive: _selectedTab == 9,
        onTap: () {
          setState(() => _selectedTab = 9);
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
        label: 'Self Healing',
        icon: Icons.spa,
        children: [
          SidebarItem(
            label: 'Meditate',
            icon: Icons.self_improvement,
            onTap: () {
              setState(() => _selectedTab = 5);
              Navigator.pop(context);
            },
          ),
          SidebarItem(
            label: 'Feel the Motion',
            icon: Icons.directions_run,
            onTap: () {
              setState(() => _selectedTab = 6);
              Navigator.pop(context);
            },
          ),
          SidebarItem(
            label: 'Gentle Self Talk',
            icon: Icons.record_voice_over,
            onTap: () {
              setState(() => _selectedTab = 7);
              Navigator.pop(context);
            },
          ),
          SidebarItem(
            label: 'Mood Tracker',
            icon: Icons.mood,
            onTap: () {
              setState(() => _selectedTab = 8);
              Navigator.pop(context);
            },
          ),
        ],
        onTap: () {},
      ),
      SidebarItem(
        label: 'Relaxing Games',
        icon: Icons.gamepad,
        isActive: _selectedTab == 10,
        onTap: () {
          setState(() => _selectedTab = 10);
          Navigator.pop(context);
        },
      ),
      SidebarItem(
        label: 'Medicines',
        icon: Icons.medication,
        isActive: _selectedTab == 11,
        onTap: () {
          setState(() => _selectedTab = 11);
          Navigator.pop(context);
        },
      ),
      SidebarItem(
        label: 'Prescriptions',
        icon: Icons.assignment,
        isActive: _selectedTab == 12,
        onTap: () {
          setState(() => _selectedTab = 12);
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
        label: 'Call History',
        icon: Icons.history,
        isActive: _selectedTab == 13,
        onTap: () {
          setState(() => _selectedTab = 13);
          Navigator.pop(context);
        },
      ),
      SidebarItem(
        label: 'Wallet',
        icon: Icons.wallet_giftcard,
        isActive: _selectedTab == 14,
        onTap: () {
          setState(() => _selectedTab = 14);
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

  Widget _buildCounselorsTab() {
    return const Center(
      child: Text('Counselors - Coming Soon'),
    );
  }

  Widget _buildMeditateTab() {
    return const Center(
      child: Text('Meditation - Coming Soon'),
    );
  }

  Widget _buildMotionTab() {
    return const Center(
      child: Text('Feel the Motion - Coming Soon'),
    );
  }

  Widget _buildSelfTalkTab() {
    return const Center(
      child: Text('Gentle Self Talk - Coming Soon'),
    );
  }

  Widget _buildMoodTrackerTab() {
    return const Center(
      child: Text('Mood Tracker - Coming Soon'),
    );
  }

  Widget _buildGamesTab() {
    return const Center(
      child: Text('Relaxing Games - Coming Soon'),
    );
  }

  Widget _buildMedicinesTab() {
    return const Center(
      child: Text('Medicines - Coming Soon'),
    );
  }

  Widget _buildPrescriptionsTab() {
    return const Center(
      child: Text('Prescriptions - Coming Soon'),
    );
  }

  Widget _buildCallHistoryTab() {
    return const Center(
      child: Text('Call History - Coming Soon'),
    );
  }

  Widget _buildWalletTab() {
    return const Center(
      child: Text('Wallet - Coming Soon'),
    );
  }
}
