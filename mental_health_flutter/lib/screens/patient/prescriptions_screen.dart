import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../widgets/custom_card.dart';

class PrescriptionsScreen extends StatefulWidget {
  const PrescriptionsScreen({super.key});

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen> {
  final List<Prescription> prescriptions = [
    Prescription(
      id: 'RX001',
      date: DateTime.now().subtract(const Duration(days: 30)),
      doctorName: 'Dr. Smith',
      medications: ['Sertraline 50mg', 'Melatonin 3mg'],
      notes: 'For anxiety and sleep issues. Follow up in 2 weeks.',
      status: 'Active',
    ),
    Prescription(
      id: 'RX002',
      date: DateTime.now().subtract(const Duration(days: 10)),
      doctorName: 'Dr. Johnson',
      medications: ['Vitamin B12 1000mcg', 'Iron supplement'],
      notes: 'For deficiency. Take with food.',
      status: 'Active',
    ),
    Prescription(
      id: 'RX003',
      date: DateTime.now().subtract(const Duration(days: 60)),
      doctorName: 'Dr. Williams',
      medications: ['Ibuprofen 400mg'],
      notes: 'For pain management as needed.',
      status: 'Completed',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prescriptions'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Prescriptions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...prescriptions.map((rx) => _buildPrescriptionCard(rx)),
          ],
        ),
      ),
    );
  }

  Widget _buildPrescriptionCard(Prescription rx) {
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
                Text(
                  'Prescription #${rx.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: rx.status == 'Active'
                        ? ThemeConfig.successColor
                        : Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    rx.status,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Dr. ${rx.doctorName.split(' ').last}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  '${rx.date.day}/${rx.date.month}/${rx.date.year}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            const Text(
              'Medications',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            ...rx.medications
                .map((med) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle,
                              size: 16, color: ThemeConfig.successColor),
                          const SizedBox(width: 8),
                          Text(
                            med,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ))
                .toList(),
            const SizedBox(height: 12),
            const Text(
              'Notes',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              rx.notes,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.download),
                    label: const Text('Download'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeConfig.infoColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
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

class Prescription {
  final String id;
  final DateTime date;
  final String doctorName;
  final List<String> medications;
  final String notes;
  final String status;

  Prescription({
    required this.id,
    required this.date,
    required this.doctorName,
    required this.medications,
    required this.notes,
    required this.status,
  });
}
