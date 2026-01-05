import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../widgets/custom_card.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key});

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  final List<Medication> medications = [
    Medication(
      name: 'Sertraline',
      dosage: '50mg',
      frequency: 'Morning',
      duration: '3 months',
      prescribedBy: 'Dr. Smith',
      prescribedDate: DateTime.now().subtract(const Duration(days: 30)),
      sideEffects: 'Nausea, insomnia (rare)',
      instructions: 'Take with food. Do not skip doses.',
    ),
    Medication(
      name: 'Melatonin',
      dosage: '3mg',
      frequency: 'Before Sleep',
      duration: 'As needed',
      prescribedBy: 'Dr. Smith',
      prescribedDate: DateTime.now().subtract(const Duration(days: 20)),
      sideEffects: 'Mild drowsiness',
      instructions: 'Take 30 minutes before bed.',
    ),
    Medication(
      name: 'Vitamin B12',
      dosage: '1000mcg',
      frequency: 'Once daily',
      duration: '1 month',
      prescribedBy: 'Dr. Johnson',
      prescribedDate: DateTime.now().subtract(const Duration(days: 10)),
      sideEffects: 'None reported',
      instructions: 'Can be taken with or without food.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medications'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Current Medications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...medications.map((med) => _buildMedicationCard(med)),
            const SizedBox(height: 20),
            // Important Notes
            CustomCard(
              header: const Text(
                'Important Notes',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• Take medications at the same time each day',
                    style: TextStyle(fontSize: 14),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Do not stop medications without consulting your doctor',
                    style: TextStyle(fontSize: 14),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Report any side effects immediately',
                    style: TextStyle(fontSize: 14),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Keep medications out of reach of children',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationCard(Medication med) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          med.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text('${med.dosage} - ${med.frequency}'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMedicationRow('Dosage', med.dosage),
                _buildMedicationRow('Frequency', med.frequency),
                _buildMedicationRow('Duration', med.duration),
                _buildMedicationRow('Prescribed By', med.prescribedBy),
                _buildMedicationRow(
                  'Prescribed Date',
                  '${med.prescribedDate.day}/${med.prescribedDate.month}/${med.prescribedDate.year}',
                ),
                const SizedBox(height: 12),
                _buildMedicationSection('Instructions', med.instructions),
                _buildMedicationSection('Side Effects', med.sideEffects),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          content,
          style: const TextStyle(fontSize: 13),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class Medication {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;
  final String prescribedBy;
  final DateTime prescribedDate;
  final String sideEffects;
  final String instructions;

  Medication({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
    required this.prescribedBy,
    required this.prescribedDate,
    required this.sideEffects,
    required this.instructions,
  });
}
