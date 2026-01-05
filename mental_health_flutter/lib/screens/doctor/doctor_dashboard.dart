import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../config/theme_config.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/profile_card.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/appointment_card.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  int _selectedTab = 0;
  double _walletBalance = 5250.75;
  double _totalEarnings = 18500.00;
  int _totalPatients = 24;
  int _completedConsultations = 156;

  final List<String> _tabs = [
    'Dashboard',
    'Patients',
    'Appointments',
    'Earnings',
    'Chat',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      drawer: AppSidebar(
        items: _buildSidebarItems(),
      ),
      appBar: AppHeader(
        title: _tabs[_selectedTab],
        walletBalance: _walletBalance,
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: const Text('Settings'),
                onTap: () {},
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
        return _buildPatientsTab();
      case 2:
        return _buildAppointmentsTab();
      case 3:
        return _buildEarningsTab();
      case 4:
        return _buildChatsTab();
      case 5:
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
          // Stats Cards
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _buildStatCard(
                title: 'Total Patients',
                value: '$_totalPatients',
                icon: Icons.people,
                color: Colors.blue,
              ),
              _buildStatCard(
                title: 'Consultations',
                value: '$_completedConsultations',
                icon: Icons.video_call,
                color: Colors.green,
              ),
              _buildStatCard(
                title: 'Earnings',
                value: '₹${_totalEarnings.toStringAsFixed(0)}',
                icon: Icons.monetization_on,
                color: Colors.orange,
              ),
              _buildStatCard(
                title: 'Rating',
                value: '4.8',
                icon: Icons.star,
                color: Colors.amber,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Today's Appointments
          const Text(
            'Today\'s Appointments',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          AppointmentCard(
            doctorName: 'John Doe (Patient)',
            specialization: 'Consultation',
            date: '2025-01-15',
            time: '10:30 AM',
            fee: 500,
            status: 'Scheduled',
          ),
          const SizedBox(height: 12),
          AppointmentCard(
            doctorName: 'Jane Smith (Patient)',
            specialization: 'Follow-up',
            date: '2025-01-15',
            time: '02:00 PM',
            fee: 500,
            status: 'Scheduled',
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ThemeConfig.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildPatientItem('John Doe', 'john.doe@email.com', 'Active'),
        const SizedBox(height: 8),
        _buildPatientItem('Jane Smith', 'jane.smith@email.com', 'Active'),
        const SizedBox(height: 8),
        _buildPatientItem('Mike Johnson', 'mike.j@email.com', 'Active'),
        const SizedBox(height: 8),
        _buildPatientItem('Sarah Williams', 'sarah.w@email.com', 'Inactive'),
      ],
    );
  }

  Widget _buildPatientItem(String name, String email, String status) {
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
        subtitle: Text(email),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: status == 'Active' ? Colors.green : Colors.grey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        onTap: () {},
      ),
    );
  }

  Widget _buildAppointmentsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppointmentCard(
          doctorName: 'John Doe',
          specialization: 'Patient',
          date: '2025-01-15',
          time: '10:30 AM',
          fee: 500,
          status: 'Scheduled',
        ),
        const SizedBox(height: 12),
        AppointmentCard(
          doctorName: 'Jane Smith',
          specialization: 'Patient',
          date: '2025-01-15',
          time: '02:00 PM',
          fee: 500,
          status: 'Scheduled',
        ),
        const SizedBox(height: 12),
        AppointmentCard(
          doctorName: 'Mike Johnson',
          specialization: 'Patient',
          date: '2025-01-14',
          time: '03:30 PM',
          fee: 500,
          status: 'Completed',
        ),
      ],
    );
  }

  Widget _buildEarningsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Earnings',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${_totalEarnings.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: ThemeConfig.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                _buildEarningsRow('This Month', '₹4,500'),
                const SizedBox(height: 12),
                _buildEarningsRow('This Week', '₹1,200'),
                const SizedBox(height: 12),
                _buildEarningsRow('Today', '₹300'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Recent Transactions',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildTransactionItem('John Doe - Consultation', '₹500', '2025-01-15'),
          const SizedBox(height: 8),
          _buildTransactionItem('Jane Smith - Consultation', '₹500', '2025-01-15'),
          const SizedBox(height: 8),
          _buildTransactionItem('Mike Johnson - Consultation', '₹500', '2025-01-14'),
        ],
      ),
    );
  }

  Widget _buildEarningsRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionItem(String description, String amount, String date) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.receipt_long),
        title: Text(description),
        subtitle: Text(date),
        trailing: Text(
          amount,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      ),
    );
  }

  Widget _buildChatsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildChatItem('John Doe', 'Is the medicine working?', true),
        const SizedBox(height: 8),
        _buildChatItem('Jane Smith', 'Thank you for the consultation', false),
        const SizedBox(height: 8),
        _buildChatItem('Mike Johnson', 'Schedule for next week?', true),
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
        label: 'Patients',
        icon: Icons.people,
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
        label: 'Earnings',
        icon: Icons.monetization_on,
        isActive: _selectedTab == 3,
        onTap: () {
          setState(() => _selectedTab = 3);
          Navigator.pop(context);
        },
      ),
      SidebarItem(
        label: 'Chat',
        icon: Icons.chat,
        isActive: _selectedTab == 4,
        onTap: () {
          setState(() => _selectedTab = 4);
          Navigator.pop(context);
        },
      ),
      SidebarItem(
        label: 'Profile',
        icon: Icons.person,
        isActive: _selectedTab == 5,
        onTap: () {
          setState(() => _selectedTab = 5);
          Navigator.pop(context);
        },
      ),
    ];
  }
}
