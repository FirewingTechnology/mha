import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class PatientHistoryScreen extends StatefulWidget {
  const PatientHistoryScreen({super.key});

  @override
  State<PatientHistoryScreen> createState() => _PatientHistoryScreenState();
}

class _PatientHistoryScreenState extends State<PatientHistoryScreen> {
  String? selectedPatientId;

  final List<PatientRecord> patients = [
    PatientRecord(
      id: 'P001',
      name: 'John Doe',
      lastVisit: DateTime.now().subtract(const Duration(days: 5)),
      visits: 5,
      diagnosis: 'Anxiety Disorder',
      status: 'Active',
    ),
    PatientRecord(
      id: 'P002',
      name: 'Jane Smith',
      lastVisit: DateTime.now().subtract(const Duration(days: 15)),
      visits: 8,
      diagnosis: 'Depression',
      status: 'Active',
    ),
    PatientRecord(
      id: 'P003',
      name: 'Mike Johnson',
      lastVisit: DateTime.now().subtract(const Duration(days: 45)),
      visits: 3,
      diagnosis: 'Sleep Disorder',
      status: 'Inactive',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient History'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Patients',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...patients.map((patient) => _buildPatientCard(patient)),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientCard(PatientRecord patient) {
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
                      patient.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'ID: ${patient.id}',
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
                    color: patient.status == 'Active' ? Colors.green : Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    patient.status,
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
                _buildInfoColumn('Visits', '${patient.visits}'),
                _buildInfoColumn(
                  'Last Visit',
                  '${patient.lastVisit.day}/${patient.lastVisit.month}',
                ),
                _buildInfoColumn('Diagnosis', patient.diagnosis),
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
                    icon: const Icon(Icons.history),
                    label: const Text('View History'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeConfig.infoColor,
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

  Widget _buildInfoColumn(String label, String value) {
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
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class PatientRecord {
  final String id;
  final String name;
  final DateTime lastVisit;
  final int visits;
  final String diagnosis;
  final String status;

  PatientRecord({
    required this.id,
    required this.name,
    required this.lastVisit,
    required this.visits,
    required this.diagnosis,
    required this.status,
  });
}
