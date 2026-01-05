import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class CounselorEarningsScreen extends StatefulWidget {
  const CounselorEarningsScreen({super.key});

  @override
  State<CounselorEarningsScreen> createState() =>
      _CounselorEarningsScreenState();
}

class _CounselorEarningsScreenState extends State<CounselorEarningsScreen> {
  final List<EarningRecord> earnings = [
    EarningRecord(
      id: 'E001',
      type: 'Session',
      clientName: 'John Doe',
      amount: 800,
      date: DateTime.now().subtract(const Duration(days: 2)),
      status: 'Paid',
    ),
    EarningRecord(
      id: 'E002',
      type: 'Session',
      clientName: 'Jane Smith',
      amount: 1200,
      date: DateTime.now().subtract(const Duration(days: 5)),
      status: 'Paid',
    ),
    EarningRecord(
      id: 'E003',
      type: 'Package',
      clientName: 'Mike Johnson',
      amount: 5000,
      date: DateTime.now().subtract(const Duration(days: 10)),
      status: 'Paid',
    ),
    EarningRecord(
      id: 'E004',
      type: 'Session',
      clientName: 'Sarah Lee',
      amount: 800,
      date: DateTime.now().subtract(const Duration(days: 15)),
      status: 'Pending',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final totalEarnings = earnings.fold(0.0, (sum, e) => sum + e.amount);
    final paidEarnings = earnings
        .where((e) => e.status == 'Paid')
        .fold(0.0, (sum, e) => sum + e.amount);
    final pendingEarnings = earnings
        .where((e) => e.status == 'Pending')
        .fold(0.0, (sum, e) => sum + e.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Earnings'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Earnings Summary
            Row(
              children: [
                Expanded(
                  child: _buildEarningSummaryCard(
                    'Total Earned',
                    '₹${totalEarnings.toInt()}',
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildEarningSummaryCard(
                    'Paid',
                    '₹${paidEarnings.toInt()}',
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildEarningSummaryCard(
                    'Pending',
                    '₹${pendingEarnings.toInt()}',
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildEarningSummaryCard(
                    'This Month',
                    '₹8000',
                    ThemeConfig.secondaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Recent Earnings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...earnings.map((earning) => _buildEarningCard(earning)),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningSummaryCard(String label, String amount, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              amount,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningCard(EarningRecord earning) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ThemeConfig.secondaryColor.withOpacity(0.1),
              ),
              child: Icon(
                Icons.attach_money,
                color: ThemeConfig.secondaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    earning.clientName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    earning.type,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    '${earning.date.day}/${earning.date.month}/${earning.date.year}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${earning.amount}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.green,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: earning.status == 'Paid'
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    earning.status,
                    style: TextStyle(
                      fontSize: 10,
                      color: earning.status == 'Paid' ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EarningRecord {
  final String id;
  final String type;
  final String clientName;
  final double amount;
  final DateTime date;
  final String status;

  EarningRecord({
    required this.id,
    required this.type,
    required this.clientName,
    required this.amount,
    required this.date,
    required this.status,
  });
}
