import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/theme_config.dart';
import '../../services/appointment_service.dart';
import '../../services/payment_service.dart';
import '../../services/assessment_service.dart';
import '../../services/chat_service.dart';
import 'package:logger/logger.dart';
import 'advanced_doctor_search_screen.dart';
import 'appointments_screen.dart';
import 'doctor_availability_calendar_screen.dart';

class EnhancedPatientDashboard extends StatefulWidget {
  const EnhancedPatientDashboard({super.key});

  @override
  State<EnhancedPatientDashboard> createState() =>
      _EnhancedPatientDashboardState();
}

class _EnhancedPatientDashboardState extends State<EnhancedPatientDashboard>
    with SingleTickerProviderStateMixin {
  final AppointmentService _appointmentService = AppointmentService();
  final PaymentService _paymentService = PaymentService();
  final AssessmentService _assessmentService = AssessmentService();
  final ChatService _chatService = ChatService();
  final Logger _logger = Logger();

  bool _isLoading = true;

  // Dashboard data
  double _walletBalance = 0.0;
  List<dynamic> _upcomingAppointments = [];
  List<dynamic> _availableDoctors = [];
  List<dynamic> _chatRooms = [];
  List<dynamic> _availableAssessments = [];

  int _completedSessions = 0;
  int _totalSpent = 0;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    try {
      await Future.wait([
        _loadWallet(),
        _loadAppointments(),
        _loadDoctors(),
        _loadChats(),
        _loadAssessments(),
      ]);

      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      _logger.e('Error loading dashboard data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load data: $e')),
        );
      }
    }
  }

  Future<void> _loadWallet() async {
    try {
      final wallet = await _paymentService.getWallet();
      if (wallet != null && mounted) {
        setState(() => _walletBalance = wallet.balance ?? 0.0);
      }
    } catch (e) {
      _logger.e('Error loading wallet: $e');
    }
  }

  Future<void> _loadAppointments() async {
    try {
      final appointments = await _appointmentService.getAppointments();

      // Filter upcoming and completed
      final now = DateTime.now();
      final upcoming = appointments
          .where((a) =>
              DateTime.parse(a.scheduledDate ?? '').isAfter(now))
          .toList();

      final completed = appointments
          .where((a) => DateTime.parse(a.scheduledDate ?? '').isBefore(now))
          .toList();

      if (mounted) {
        setState(() {
          _upcomingAppointments = upcoming;
          _completedSessions = completed.length;
        });
      }
    } catch (e) {
      _logger.e('Error loading appointments: $e');
    }
  }

  Future<void> _loadDoctors() async {
    try {
      final response = await _appointmentService.getDoctorsWithFilters({
        'limit': 6,
        'sort': 'rating',
        'order': 'desc',
      });

      final doctors = response['doctors'] ?? [];

      if (mounted) {
        setState(() => _availableDoctors = doctors);
      }
    } catch (e) {
      _logger.e('Error loading doctors: $e');
    }
  }

  Future<void> _loadChats() async {
    try {
      final chats = await _chatService.getChatRooms();
      if (mounted) {
        setState(() => _chatRooms = chats.take(3).toList());
      }
    } catch (e) {
      _logger.e('Error loading chats: $e');
    }
  }

  Future<void> _loadAssessments() async {
    try {
      final assessments = await _assessmentService.getAvailableAssessments();
      if (mounted) {
        setState(() => _availableAssessments = assessments.take(3).toList());
      }
    } catch (e) {
      _logger.e('Error loading assessments: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Dashboard',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: () => _loadAllData(),
              child: Icon(Icons.refresh, color: Colors.black87),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAllData,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Wallet Balance Card
                    _buildWalletCard(),
                    SizedBox(height: 20),

                    // Stats
                    _buildStatsRow(),
                    SizedBox(height: 20),

                    // Quick Actions
                    _buildQuickActionsRow(),
                    SizedBox(height: 20),

                    // Upcoming Appointments
                    Text(
                      'Upcoming Appointments',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    _upcomingAppointments.isEmpty
                        ? Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text('No upcoming appointments'),
                            ),
                          )
                        : Column(
                            children: _upcomingAppointments
                                .take(3)
                                .map((apt) =>
                                    _buildAppointmentCard(apt))
                                .toList(),
                          ),
                    SizedBox(height: 20),

                    // Available Doctors
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Top Rated Doctors',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AdvancedDoctorSearchScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'See All',
                            style: TextStyle(
                              color: ThemeConfig.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    _availableDoctors.isEmpty
                        ? Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text('No doctors available'),
                            ),
                          )
                        : SizedBox(
                            height: 240,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _availableDoctors.length,
                              itemBuilder: (_, idx) =>
                                  _buildDoctorCard(
                                    _availableDoctors[idx],
                                  ),
                            ),
                          ),
                    SizedBox(height: 20),

                    // Recent Chats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Chats',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // Navigate to chats
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Chat view coming soon')),
                            );
                          },
                          child: Text(
                            'See All',
                            style: TextStyle(
                              color: ThemeConfig.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    _chatRooms.isEmpty
                        ? Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text('No active chats'),
                            ),
                          )
                        : Column(
                            children: _chatRooms
                                .map((chat) => _buildChatCard(chat))
                                .toList(),
                          ),
                    SizedBox(height: 20),

                    // Available Assessments
                    Text(
                      'Recommended Assessments',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    _availableAssessments.isEmpty
                        ? Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text('No assessments available'),
                            ),
                          )
                        : Column(
                            children: _availableAssessments
                                .map((assessment) =>
                                    _buildAssessmentCard(assessment))
                                .toList(),
                          ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWalletCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ThemeConfig.primary, ThemeConfig.secondary],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: ThemeConfig.primary.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wallet Balance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 12),
          Text(
            '₹${_walletBalance.toStringAsFixed(2)}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Add money feature coming soon')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: ThemeConfig.primary,
                ),
                child: Text('Add Money'),
              ),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Withdraw feature coming soon')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: ThemeConfig.primary,
                ),
                child: Text('Withdraw'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Appointments',
            '${_upcomingAppointments.length}',
            Icons.calendar_today,
            Colors.blue,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Completed',
            '$_completedSessions',
            Icons.check_circle,
            Colors.green,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Assessments',
            '${_availableAssessments.length}',
            Icons.assessment,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            'Book\nAppointment',
            Icons.calendar_month,
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdvancedDoctorSearchScreen(),
                ),
              );
            },
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            'Start\nAssessment',
            Icons.assessment,
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Assessment selection coming soon')),
              );
            },
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            'Chat with\nDoctor',
            Icons.chat,
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Chat view coming soon')),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ThemeConfig.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ThemeConfig.primary.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: ThemeConfig.primary, size: 28),
            SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: ThemeConfig.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(dynamic appointment) {
    final doctorName = appointment['doctor_name'] ?? 'Dr. Unknown';
    final scheduledDate =
        DateTime.tryParse(appointment['scheduled_date'] ?? '');
    final dateStr = scheduledDate != null
        ? DateFormat('MMM d, yyyy • hh:mm a').format(scheduledDate)
        : 'N/A';
    final consultationType = appointment['consultation_type'] ?? 'Video';

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ThemeConfig.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                consultationType.toLowerCase() == 'video'
                    ? Icons.videocam
                    : Icons.call,
                color: ThemeConfig.primary,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctorName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Join call feature coming soon')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeConfig.primary,
                padding: EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text('Join'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(dynamic doctor) {
    final name = doctor['name'] ?? 'Unknown';
    final spec = doctor['specialization'] ?? 'General';
    final rating = doctor['rating'] ?? 0.0;
    final fee = doctor['consultation_fee'] ?? 500;
    final image = doctor['profile_picture'];

    return Container(
      width: 180,
      margin: EdgeInsets.only(right: 12),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DoctorAvailabilityCalendarScreen(
                  doctorId: doctor['id'],
                  doctorName: name,
                ),
              ),
            );
          },
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage:
                      image != null ? NetworkImage(image) : null,
                  backgroundColor: ThemeConfig.primary.withOpacity(0.2),
                  child: image == null
                      ? Icon(Icons.person, color: ThemeConfig.primary)
                      : null,
                ),
                SizedBox(height: 12),
                Text(
                  'Dr. $name',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  spec,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '⭐ $rating',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '₹$fee',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: ThemeConfig.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChatCard(dynamic chat) {
    final name = chat['doctor_name'] ?? 'Unknown';
    final lastMessage = chat['last_message'] ?? 'No messages';
    final timestamp = chat['updated_at'];

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: ThemeConfig.primary.withOpacity(0.2),
          child: Icon(Icons.person, color: ThemeConfig.primary),
        ),
        title: Text(name),
        subtitle: Text(
          lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Chat opening soon')),
            );
          },
          child: Icon(Icons.arrow_forward_ios, size: 16),
        ),
      ),
    );
  }

  Widget _buildAssessmentCard(dynamic assessment) {
    final title = assessment['title'] ?? 'Assessment';
    final description = assessment['description'] ?? '';
    final duration = assessment['duration'] ?? 10;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.assessment, color: Colors.orange),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    '~$duration min',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Assessment launch coming soon')),
                );
              },
              child: Text('Start'),
            ),
          ],
        ),
      ),
    );
  }
}
