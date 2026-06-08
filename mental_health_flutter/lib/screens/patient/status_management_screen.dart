import 'package:flutter/material.dart';
import '../../models/appointment_model.dart';
import '../../services/appointment_service.dart';
import 'package:intl/intl.dart';

class StatusManagementScreen extends StatefulWidget {
  const StatusManagementScreen({super.key});

  @override
  State<StatusManagementScreen> createState() => _StatusManagementScreenState();
}

class _StatusManagementScreenState extends State<StatusManagementScreen>
    with SingleTickerProviderStateMixin {
  final AppointmentService _appointmentService = AppointmentService();

  late TabController _tabController;
  List<Appointment> upcomingAppointments = [];
  List<Appointment> completedAppointments = [];
  List<Appointment> cancelledAppointments = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAppointments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    try {
      setState(() => isLoading = true);
      final appointments = await _appointmentService.getAppointments();

      setState(() {
        upcomingAppointments = appointments
            .where((a) =>
                a.scheduledAt.isAfter(DateTime.now()) &&
                (a.status == 'scheduled' || a.status == 'confirmed'))
            .toList();
        upcomingAppointments
            .sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

        completedAppointments = appointments
            .where((a) =>
                a.status == 'completed' ||
                a.scheduledAt.isBefore(DateTime.now()))
            .toList();
        completedAppointments
            .sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));

        cancelledAppointments =
            appointments.where((a) => a.status == 'cancelled').toList();
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading appointments: $e');
      setState(() {
        errorMessage = 'Failed to load appointments: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _rescheduleAppointment(Appointment appointment) async {
    final newDate = await showDatePicker(
      context: context,
      initialDate: appointment.scheduledAt.add(Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 30)),
    );

    if (newDate != null) {
      try {
        // TODO: Call API to reschedule
        Appointment(
          id: appointment.id,
          patientId: appointment.patientId,
          doctorId: appointment.doctorId,
          scheduledAt: newDate,
          type: appointment.type,
          status: 'rescheduled',
          notes: appointment.notes,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Appointment rescheduled to ${DateFormat('MMM d, yyyy').format(newDate)}'),
              backgroundColor: Colors.green,
            ),
          );
        }
        _loadAppointments();
      } catch (e) {
        debugPrint('Error rescheduling: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _cancelAppointment(Appointment appointment) async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Cancel Appointment?'),
        content: Text(
          'Are you sure you want to cancel this appointment? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Cancel', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // TODO: Call API to cancel appointment
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Appointment cancelled'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        _loadAppointments();
      } catch (e) {
        debugPrint('Error cancelling: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Appointments',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.access_time, size: 18),
                  SizedBox(width: 4),
                  Text('Upcoming'),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${upcomingAppointments.length}',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, size: 18),
                  SizedBox(width: 4),
                  Text('Completed'),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${completedAppointments.length}',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cancel, size: 18),
                  SizedBox(width: 4),
                  Text('Cancelled'),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${cancelledAppointments.length}',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      SizedBox(height: 16),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadAppointments,
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    // Upcoming Tab
                    upcomingAppointments.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No upcoming appointments',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadAppointments,
                            child: ListView.builder(
                              padding: EdgeInsets.all(12),
                              itemCount: upcomingAppointments.length,
                              itemBuilder: (_, i) =>
                                  _buildAppointmentCard(upcomingAppointments[i],
                                      isUpcoming: true),
                            ),
                          ),
                    // Completed Tab
                    completedAppointments.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No completed appointments',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadAppointments,
                            child: ListView.builder(
                              padding: EdgeInsets.all(12),
                              itemCount: completedAppointments.length,
                              itemBuilder: (_, i) =>
                                  _buildAppointmentCard(completedAppointments[i],
                                      isUpcoming: false),
                            ),
                          ),
                    // Cancelled Tab
                    cancelledAppointments.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.cancel_outlined,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No cancelled appointments',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadAppointments,
                            child: ListView.builder(
                              padding: EdgeInsets.all(12),
                              itemCount: cancelledAppointments.length,
                              itemBuilder: (_, i) =>
                                  _buildAppointmentCard(cancelledAppointments[i],
                                      isUpcoming: false),
                            ),
                          ),
                  ],
                ),
    );
  }

  Widget _buildAppointmentCard(Appointment appointment,
      {required bool isUpcoming}) {
    final dateFormat = DateFormat('MMM d, yyyy');
    final timeFormat = DateFormat('hh:mm a');
    final date = dateFormat.format(appointment.scheduledAt);
    final time = timeFormat.format(appointment.scheduledAt);

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dr. ${appointment.doctorName ?? 'Unknown'}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(appointment.status)
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getStatusLabel(appointment.status),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(appointment.status),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                SizedBox(width: 8),
                Text(date, style: TextStyle(color: Colors.grey[600])),
                SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                SizedBox(width: 8),
                Text(time, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    _getTypeIcon(appointment.type ?? ''),
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  SizedBox(width: 8),
                  Text(
                    _getTypeLabel(appointment.type ?? ''),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            if (isUpcoming)
              Column(
                children: [
                  SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () =>
                            _rescheduleAppointment(appointment),
                        icon: Icon(Icons.edit, size: 16),
                        label: Text('Reschedule'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _cancelAppointment(appointment),
                        icon: Icon(Icons.close, size: 16),
                        label: Text('Cancel'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: BorderSide(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
      case 'scheduled':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'confirmed':
        return 'Confirmed';
      case 'scheduled':
        return 'Scheduled';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status.toUpperCase();
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'video_call':
        return Icons.videocam;
      case 'audio_call':
        return Icons.call;
      case 'chat':
        return Icons.chat;
      default:
        return Icons.video_call;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'video_call':
        return 'Video Call';
      case 'audio_call':
        return 'Audio Call';
      case 'chat':
        return 'Chat';
      default:
        return type;
    }
  }
}
