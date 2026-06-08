import 'package:flutter/material.dart';
import '../../services/prescription_service.dart';
import 'package:intl/intl.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen>
    with SingleTickerProviderStateMixin {
  final PrescriptionService _prescriptionService = PrescriptionService();

  late TabController _tabController;
  List<Prescription> prescriptions = [];
  List<MedicalRecord> labReports = [];
  List<MedicalRecord> assessments = [];
  List<MedicalRecord> documents = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadMedicalRecords();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMedicalRecords() async {
    try {
      setState(() => isLoading = true);

      final rx = await _prescriptionService.getPrescriptions();

      // TODO: Load lab reports, assessments, and documents from respective services
      setState(() {
        prescriptions = rx;
        labReports = [
          MedicalRecord(
            id: '1',
            patientId: '',
            title: 'Blood Report',
            type: 'lab',
            date: DateTime.now().subtract(const Duration(days: 10)),
            fileUrl: '',
            doctor: 'Dr. Smith',
          ),
          MedicalRecord(
            id: '2',
            patientId: '',
            title: 'Wellness Check',
            type: 'lab',
            date: DateTime.now().subtract(const Duration(days: 30)),
            fileUrl: '',
            doctor: 'Dr. Johnson',
          ),
        ];
        assessments = [
          MedicalRecord(
            id: '3',
            patientId: '',
            title: 'PHQ-9 Assessment',
            type: 'assessment',
            date: DateTime.now().subtract(const Duration(days: 5)),
            fileUrl: '',
            doctor: 'Mental Health System',
            details: 'Score: 15 (Mild depression)',
          ),
          MedicalRecord(
            id: '4',
            patientId: '',
            title: 'GAD-7 Assessment',
            type: 'assessment',
            date: DateTime.now().subtract(const Duration(days: 20)),
            fileUrl: '',
            doctor: 'Mental Health System',
            details: 'Score: 8 (Mild anxiety)',
          ),
        ];
        documents = [
          MedicalRecord(
            id: '5',
            patientId: '',
            title: 'Medication Guide',
            type: 'document',
            date: DateTime.now().subtract(const Duration(days: 45)),
            fileUrl: '',
            doctor: 'Dr. Williams',
          ),
          MedicalRecord(
            id: '6',
            patientId: '',
            title: 'Treatment Plan',
            type: 'document',
            date: DateTime.now().subtract(const Duration(days: 60)),
            fileUrl: '',
            doctor: 'Dr. Kapoor',
          ),
        ];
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
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
          tabs: const [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medication_rounded, size: 18),
                  SizedBox(width: 4),
                  Text('Prescriptions'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bloodtype, size: 18),
                  SizedBox(width: 4),
                  Text('Lab Reports'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assessment, size: 18),
                  SizedBox(width: 4),
                  Text('Assessments'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.description, size: 18),
                  SizedBox(width: 4),
                  Text('Documents'),
                ],
              ),
            ),
          ],
        ),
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
              : TabBarView(
                  controller: _tabController,
                  children: [
                    // Prescriptions Tab
                    prescriptions.isEmpty
                        ? _buildEmptyState(
                            icon: Icons.medication_rounded,
                            title: 'No Prescriptions',
                            message:
                                'You don\'t have any prescriptions yet',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: prescriptions.length,
                            itemBuilder: (_, i) =>
                                _buildPrescriptionCard(prescriptions[i]),
                          ),
                    // Lab Reports Tab
                    labReports.isEmpty
                        ? _buildEmptyState(
                            icon: Icons.bloodtype,
                            title: 'No Lab Reports',
                            message:
                                'You don\'t have any lab reports yet',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: labReports.length,
                            itemBuilder: (_, i) =>
                                _buildRecordCard(labReports[i]),
                          ),
                    // Assessments Tab
                    assessments.isEmpty
                        ? _buildEmptyState(
                            icon: Icons.assessment,
                            title: 'No Assessments',
                            message:
                                'You haven\'t completed any assessments yet',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: assessments.length,
                            itemBuilder: (_, i) =>
                                _buildRecordCard(assessments[i]),
                          ),
                    // Documents Tab
                    documents.isEmpty
                        ? _buildEmptyState(
                            icon: Icons.description,
                            title: 'No Documents',
                            message: 'You don\'t have any documents yet',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: documents.length,
                            itemBuilder: (_, i) =>
                                _buildRecordCard(documents[i]),
                          ),
                  ],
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

  Widget _buildRecordCard(MedicalRecord record) {
    final dateFormat = DateFormat('MMM d, yyyy');
    final recordDate = dateFormat.format(record.date);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getRecordColor(record.type).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getRecordIcon(record.type),
            color: _getRecordColor(record.type),
          ),
        ),
        title: Text(
          record.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              record.doctor,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              recordDate,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            if (record.details != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  record.details!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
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
              onTap: () => _downloadRecord(record),
            ),
            PopupMenuItem(
              child: const Row(
                children: [
                  Icon(Icons.share, size: 18),
                  SizedBox(width: 8),
                  Text('Share'),
                ],
              ),
              onTap: () => _shareRecord(record),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getRecordIcon(String type) {
    switch (type) {
      case 'lab':
        return Icons.bloodtype;
      case 'assessment':
        return Icons.assessment;
      case 'document':
        return Icons.description;
      default:
        return Icons.file_copy;
    }
  }

  Color _getRecordColor(String type) {
    switch (type) {
      case 'lab':
        return Colors.red;
      case 'assessment':
        return Colors.orange;
      case 'document':
        return Colors.green;
      default:
        return Colors.grey;
    }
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
