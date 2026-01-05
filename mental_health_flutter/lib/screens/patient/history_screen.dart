import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../widgets/custom_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final List<HistoryItem> history = [
    HistoryItem(
      type: 'appointment',
      title: 'Consultation with Dr. Smith',
      date: DateTime.now().subtract(const Duration(days: 5)),
      description: 'Mental wellness check-up',
      status: 'Completed',
      details: 'Discussed anxiety management strategies',
    ),
    HistoryItem(
      type: 'prescription',
      title: 'Prescription issued',
      date: DateTime.now().subtract(const Duration(days: 10)),
      description: 'Sertraline 50mg prescribed',
      status: 'Active',
      details: 'For anxiety treatment',
    ),
    HistoryItem(
      type: 'medication',
      title: 'Medication refill',
      date: DateTime.now().subtract(const Duration(days: 15)),
      description: 'Melatonin refilled',
      status: 'Completed',
      details: '30-day supply',
    ),
    HistoryItem(
      type: 'chat',
      title: 'Message from Dr. Johnson',
      date: DateTime.now().subtract(const Duration(days: 3)),
      description: 'Follow-up consultation scheduled',
      status: 'Read',
      details: 'Check-up appointment on 15th Jan',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Activity History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final item = history[index];
                return _buildHistoryItem(item);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(HistoryItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _getHistoryColor(item.type).withOpacity(0.2),
              ),
              child: Icon(
                _getHistoryIcon(item.type),
                color: _getHistoryColor(item.type),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(item.status),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.status,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.date.day}/${item.date.month}/${item.date.year}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                  if (item.details.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      item.details,
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getHistoryIcon(String type) {
    switch (type) {
      case 'appointment':
        return Icons.calendar_today;
      case 'prescription':
        return Icons.description;
      case 'medication':
        return Icons.local_pharmacy;
      case 'chat':
        return Icons.message;
      default:
        return Icons.info;
    }
  }

  Color _getHistoryColor(String type) {
    switch (type) {
      case 'appointment':
        return Colors.blue;
      case 'prescription':
        return Colors.orange;
      case 'medication':
        return Colors.green;
      case 'chat':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return ThemeConfig.successColor;
      case 'active':
        return ThemeConfig.infoColor;
      case 'read':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}

class HistoryItem {
  final String type;
  final String title;
  final DateTime date;
  final String description;
  final String status;
  final String details;

  HistoryItem({
    required this.type,
    required this.title,
    required this.date,
    required this.description,
    required this.status,
    required this.details,
  });
}
