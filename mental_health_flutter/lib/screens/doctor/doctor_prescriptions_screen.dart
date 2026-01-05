import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class DoctorPrescriptionsScreen extends StatefulWidget {
  const DoctorPrescriptionsScreen({super.key});

  @override
  State<DoctorPrescriptionsScreen> createState() =>
      _DoctorPrescriptionsScreenState();
}

class _DoctorPrescriptionsScreenState extends State<DoctorPrescriptionsScreen> {
  final List<DoctorPrescription> prescriptions = [
    DoctorPrescription(
      id: 'RX001',
      patientName: 'John Doe',
      patientId: 'P001',
      date: DateTime.now().subtract(const Duration(days: 2)),
      medications: ['Sertraline 50mg - Once daily', 'Melatonin 3mg - Before sleep'],
      notes: 'For anxiety and sleep issues',
      status: 'Active',
    ),
    DoctorPrescription(
      id: 'RX002',
      patientName: 'Jane Smith',
      patientId: 'P002',
      date: DateTime.now().subtract(const Duration(days: 5)),
      medications: ['Propranolol 20mg - Twice daily'],
      notes: 'For panic attacks',
      status: 'Active',
    ),
    DoctorPrescription(
      id: 'RX003',
      patientName: 'Mike Johnson',
      patientId: 'P003',
      date: DateTime.now().subtract(const Duration(days: 10)),
      medications: ['Vitamin B12 1000mcg - Daily'],
      notes: 'For energy and mood support',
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddPrescriptionDialog(),
        backgroundColor: ThemeConfig.secondaryColor,
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Patient Prescriptions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...prescriptions
                .map((prescription) => _buildPrescriptionCard(prescription)),
          ],
        ),
      ),
    );
  }

  Widget _buildPrescriptionCard(DoctorPrescription prescription) {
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
                      prescription.patientName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'ID: ${prescription.patientId}',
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
                    color: prescription.status == 'Active'
                        ? Colors.green
                        : Colors.grey,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    prescription.status,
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
            const Text(
              'Medications',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            ...prescription.medications
                .map((med) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle,
                              size: 14, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              med,
                              style: const TextStyle(fontSize: 12),
                            ),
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
              prescription.notes,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Date: ${prescription.date.day}/${prescription.date.month}/${prescription.date.year}',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddPrescriptionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Prescription'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Patient Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Medications',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., Sertraline 50mg - Once daily',
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: ThemeConfig.secondaryColor,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class DoctorPrescription {
  final String id;
  final String patientName;
  final String patientId;
  final DateTime date;
  final List<String> medications;
  final String notes;
  final String status;

  DoctorPrescription({
    required this.id,
    required this.patientName,
    required this.patientId,
    required this.date,
    required this.medications,
    required this.notes,
    required this.status,
  });
}
