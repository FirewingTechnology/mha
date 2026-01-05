import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class CounselorClientsScreen extends StatefulWidget {
  const CounselorClientsScreen({super.key});

  @override
  State<CounselorClientsScreen> createState() => _CounselorClientsScreenState();
}

class _CounselorClientsScreenState extends State<CounselorClientsScreen> {
  final List<ClientRecord> clients = [
    ClientRecord(
      id: 'C001',
      name: 'John Doe',
      joinDate: DateTime.now().subtract(const Duration(days: 30)),
      lastSession: DateTime.now().subtract(const Duration(days: 2)),
      sessionCount: 5,
      status: 'Active',
      concern: 'Anxiety management',
    ),
    ClientRecord(
      id: 'C002',
      name: 'Jane Smith',
      joinDate: DateTime.now().subtract(const Duration(days: 60)),
      lastSession: DateTime.now().subtract(const Duration(days: 7)),
      sessionCount: 10,
      status: 'Active',
      concern: 'Depression support',
    ),
    ClientRecord(
      id: 'C003',
      name: 'Mike Johnson',
      joinDate: DateTime.now().subtract(const Duration(days: 90)),
      lastSession: DateTime.now().subtract(const Duration(days: 45)),
      sessionCount: 8,
      status: 'Inactive',
      concern: 'Stress management',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Clients'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Clients & Sessions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...clients.map((client) => _buildClientCard(client)),
          ],
        ),
      ),
    );
  }

  Widget _buildClientCard(ClientRecord client) {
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
                      client.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'ID: ${client.id}',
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
                    color: client.status == 'Active' ? Colors.green : Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    client.status,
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
            Text(
              client.concern,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildClientInfo('Sessions', '${client.sessionCount}'),
                _buildClientInfo(
                  'Last Session',
                  '${client.lastSession.day}/${client.lastSession.month}',
                ),
                _buildClientInfo(
                  'Member Since',
                  '${client.joinDate.day}/${client.joinDate.month}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.event),
                    label: const Text('Schedule'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeConfig.secondaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.message),
                    label: const Text('Message'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientInfo(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class ClientRecord {
  final String id;
  final String name;
  final DateTime joinDate;
  final DateTime lastSession;
  final int sessionCount;
  final String status;
  final String concern;

  ClientRecord({
    required this.id,
    required this.name,
    required this.joinDate,
    required this.lastSession,
    required this.sessionCount,
    required this.status,
    required this.concern,
  });
}
