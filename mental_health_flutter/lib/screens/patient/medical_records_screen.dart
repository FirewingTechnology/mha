import 'package:flutter/material.dart';
import '../../services/prescription_service.dart';
import 'package:intl/intl.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  final PrescriptionService _prescriptionService = PrescriptionService();



  bool isLoading = true;
  String? errorMessage;
  List<Prescription> prescriptions = [];

  @override
  void initState() {
    super.initState();
    _loadMedicalRecords();
  }

  Future<void> _loadMedicalRecords() async {
    try {
      setState(() => isLoading = true);

      final rx = await _prescriptionService.getPrescriptions();

      // We currently only support Prescriptions
      setState(() {
        prescriptions = rx;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading medical records: $e');
      setState(() {
        errorMessage = 'Failed to load medical records: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _downloadRecord(MedicalRecord record) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Downloading ${record.title}...')),
      );

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${record.title} downloaded'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error downloading record: $e');
    }
  }

  void _shareRecord(MedicalRecord record) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Record'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Share "${record.title}" with:'),
            const SizedBox(height: 16),
            const TextField(
              decoration: InputDecoration(
                hintText: 'Doctor email or ID',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Record shared successfully')),
              );
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Medical Records',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black87),
        // Removed unused tabs
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadMedicalRecords,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : prescriptions.isEmpty
                  ? _buildEmptyState(
                      icon: Icons.medication_rounded,
                      title: 'No Prescriptions',
                      message: 'You don\'t have any prescriptions yet',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: prescriptions.length,
                      itemBuilder: (_, i) => _buildPrescriptionCard(prescriptions[i]),
                    ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionCard(Prescription prescription) {
    final dateFormat = DateFormat('MMM d, yyyy');
    final issuedDate = dateFormat.format(prescription.issuedDate);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.medication_rounded, color: Colors.blue),
        ),
        title: Text(
          'Prescription #${prescription.id.substring(0, prescription.id.length.clamp(0, 8))}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Dr. ${prescription.doctorId}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              issuedDate,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: const Row(
                children: [
                  Icon(Icons.download, size: 18),
                  SizedBox(width: 8),
                  Text('Download'),
                ],
              ),
              onTap: () => _downloadRecord(
                MedicalRecord(
                  id: prescription.id,
                  patientId: prescription.patientId,
                  title: 'Prescription',
                  type: 'prescription',
                  date: prescription.issuedDate,
                  fileUrl: '',
                  doctor: prescription.doctorId,
                ),
              ),
            ),
            PopupMenuItem(
              child: const Row(
                children: [
                  Icon(Icons.share, size: 18),
                  SizedBox(width: 8),
                  Text('Share'),
                ],
              ),
              onTap: () => _shareRecord(
                MedicalRecord(
                  id: prescription.id,
                  patientId: prescription.patientId,
                  title: 'Prescription',
                  type: 'prescription',
                  date: prescription.issuedDate,
                  fileUrl: '',
                  doctor: prescription.doctorId,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class MedicalRecord {
  final String id;
  final String patientId;
  final String title;
  final String type; // 'lab', 'assessment', 'document', 'prescription'
  final DateTime date;
  final String fileUrl;
  final String doctor;
  final String? details;

  MedicalRecord({
    required this.id,
    required this.patientId,
    required this.title,
    required this.type,
    required this.date,
    required this.fileUrl,
    required this.doctor,
    this.details,
  });
}
