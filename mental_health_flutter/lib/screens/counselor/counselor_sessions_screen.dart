import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class CounselorSessionsScreen extends StatefulWidget {
  const CounselorSessionsScreen({super.key});

  @override
  State<CounselorSessionsScreen> createState() =>
      _CounselorSessionsScreenState();
}

class _CounselorSessionsScreenState extends State<CounselorSessionsScreen> {
  final List<Session> sessions = [
    Session(
      id: 'S001',
      clientName: 'John Doe',
      clientId: 'C001',
      date: DateTime.now().add(const Duration(days: 2)),
      time: '10:00 AM',
      duration: '60 min',
      type: 'Video Call',
      status: 'Scheduled',
      notes: '',
    ),
    Session(
      id: 'S002',
      clientName: 'Jane Smith',
      clientId: 'C002',
      date: DateTime.now().subtract(const Duration(days: 1)),
      time: '02:00 PM',
      duration: '45 min',
      type: 'In-person',
      status: 'Completed',
      notes: 'Discussed coping strategies and progress',
    ),
    Session(
      id: 'S003',
      clientName: 'Mike Johnson',
      clientId: 'C003',
      date: DateTime.now().add(const Duration(days: 5)),
      time: '03:30 PM',
      duration: '60 min',
      type: 'Video Call',
      status: 'Scheduled',
      notes: '',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sessions'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: ThemeConfig.secondaryColor,
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Upcoming & Past Sessions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...sessions.map((session) => _buildSessionCard(session)),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionCard(Session session) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.clientName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'ID: ${session.clientId}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(session.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    session.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      '${session.date.day}/${session.date.month}/${session.date.year}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      session.time,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.timer, size: 14, color: Colors.grey),
                    const SizedBox(width: 6),
                    Text(
                      session.duration,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Icon(
                    session.type == 'Video Call' ? Icons.videocam : Icons.person,
                    size: 16,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    session.type,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (session.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Notes',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                session.notes,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (session.status == 'Scheduled') ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.video_call),
                      label: const Text('Join'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ThemeConfig.secondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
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
      case 'Scheduled':
        return Colors.blue;
      case 'Completed':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class Session {
  final String id;
  final String clientName;
  final String clientId;
  final DateTime date;
  final String time;
  final String duration;
  final String type;
  final String status;
  final String notes;

  Session({
    required this.id,
    required this.clientName,
    required this.clientId,
    required this.date,
    required this.time,
    required this.duration,
    required this.type,
    required this.status,
    required this.notes,
  });
}
