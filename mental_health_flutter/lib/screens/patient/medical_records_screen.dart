import 'package:flutter/material.dart';
import 'package:mental_health_flutter/models/models.dart';
import 'package:mental_health_flutter/services/prescription_service.dart';
import 'package:logger/logger.dart';
import 'package:intl/intl.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({Key? key}) : super(key: key);

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen>
    with SingleTickerProviderStateMixin {
  final PrescriptionService _prescriptionService = PrescriptionService();
  final Logger _logger = Logger();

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
            date: DateTime.now().subtract(Duration(days: 10)),
            fileUrl: '',
            doctor: 'Dr. Smith',
          ),
          MedicalRecord(
            id: '2',
            patientId: '',
            title: 'Wellness Check',
            type: 'lab',
            date: DateTime.now().subtract(Duration(days: 30)),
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
            date: DateTime.now().subtract(Duration(days: 5)),
            fileUrl: '',
            doctor: 'Mental Health System',
            details: 'Score: 15 (Mild depression)',
          ),
          MedicalRecord(
            id: '4',
            patientId: '',
            title: 'GAD-7 Assessment',
            type: 'assessment',
            date: DateTime.now().subtract(Duration(days: 20)),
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
            date: DateTime.now().subtract(Duration(days: 45)),
            fileUrl: '',
            doctor: 'Dr. Williams',
          ),
          MedicalRecord(
            id: '6',
            patientId: '',
            title: 'Treatment Plan',
            type: 'document',
            date: DateTime.now().subtract(Duration(days: 60)),
            fileUrl: '',
            doctor: 'Dr. Kapoor',
          ),
        ];
        isLoading = false;
      });
    } catch (e) {
      _logger.e('Error loading medical records: $e');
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

      // TODO: Implement download functionality
      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${record.title} downloaded'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _logger.e('Error downloading record: $e');
    }
  }

  void _shareRecord(MedicalRecord record) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Share Record'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Share "${record.title}" with:'),
            SizedBox(height: 16),
            TextField(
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
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Record shared successfully')),
              );
            },
            child: Text('Share'),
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
        title: Text(
          'Medical Records',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.prescription_2, size: 18),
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
          ? Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.red,
                      ),
                      SizedBox(height: 16),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadMedicalRecords,
                        child: Text('Retry'),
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
                            icon: Icons.prescription_2,
                            title: 'No Prescriptions',
                            message: 'You don\'t have any prescriptions yet',
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(12),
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
                            padding: EdgeInsets.all(12),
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
                            padding: EdgeInsets.all(12),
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
                            padding: EdgeInsets.all(12),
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
          SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionCard(Prescription prescription) {
    final dateFormat = DateFormat('MMM d, yyyy');
    final issuedDate = prescription.issuedDate != null
        ? dateFormat.format(prescription.issuedDate!)
        : 'N/A';

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.prescription_2, color: Colors.blue),
        ),
        title: Text(
          'Prescription #${prescription.id.substring(0, 8)}',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              'Dr. ${prescription.doctorName ?? 'Unknown'}',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              issuedDate,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: Row(
                children: [
                  Icon(Icons.download, size: 18),
                  SizedBox(width: 8),
                  Text('Download'),
                ],
              ),
              onTap: () => _downloadRecord(
                MedicalRecord(
                  id: prescription.id,
                  patientId: '',
                  title: 'Prescription',
                  type: 'prescription',
                  date: prescription.issuedDate ?? DateTime.now(),
                  fileUrl: '',
                ),
              ),
            ),
            PopupMenuItem(
              child: Row(
                children: [
                  Icon(Icons.share, size: 18),
                  SizedBox(width: 8),
                  Text('Share'),
                ],
              ),
              onTap: () => _shareRecord(
                MedicalRecord(
                  id: prescription.id,
                  patientId: '',
                  title: 'Prescription',
                  type: 'prescription',
                  date: prescription.issuedDate ?? DateTime.now(),
                  fileUrl: '',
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
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getRecordColor(record.type).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getRecordIcon(record.type),
            color: _getRecordColor(record.type),
          ),
        ),
        title: Text(
          record.title,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              record.doctor,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              recordDate,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            if (record.details != null)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  record.details!,
                  style: TextStyle(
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
              child: Row(
                children: [
                  Icon(Icons.download, size: 18),
                  SizedBox(width: 8),
                  Text('Download'),
                ],
              ),
              onTap: () => _downloadRecord(record),
            ),
            PopupMenuItem(
              child: Row(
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
