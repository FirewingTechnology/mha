import 'package:flutter/material.dart';

import 'package:mental_health_flutter/services/prescription_service.dart';
import 'package:logger/logger.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

class PrescriptionsScreen extends StatefulWidget {
  const PrescriptionsScreen({Key? key}) : super(key: key);

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen>
    with SingleTickerProviderStateMixin {
  final PrescriptionService _prescriptionService = PrescriptionService();
  final Logger _logger = Logger();

  late TabController _tabController;
  List<Prescription> allPrescriptions = [];
  List<Prescription> activePrescriptions = [];
  List<Prescription> expiredPrescriptions = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPrescriptions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPrescriptions() async {
    try {
      setState(() => isLoading = true);

      // Load active prescriptions
      final active = await _prescriptionService.getActivePrescriptions();

      // Load all prescriptions to get expired ones
      final all = await _prescriptionService.getPrescriptions();

      setState(() {
        allPrescriptions = all;
        activePrescriptions = active;
        expiredPrescriptions = all
            .where((p) =>
                p.expiryDate != null &&
                p.expiryDate!.isBefore(DateTime.now()))
            .toList();
        isLoading = false;
      });
    } catch (e) {
      _logger.e('Error loading prescriptions: $e');
      setState(() {
        errorMessage = 'Failed to load prescriptions: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _downloadPrescriptionPDF(String prescriptionId) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Downloading PDF...')),
      );

      final pdfBytes =
          await _prescriptionService.downloadPrescriptionPDF(prescriptionId);

      if (pdfBytes != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('PDF downloaded successfully')),
          );
        }
      }
    } catch (e) {
      _logger.e('Error downloading PDF: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to download PDF: $e')),
        );
      }
    }
  }

  Future<void> _sharePrescription(Prescription prescription) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preparing to share...')),
      );

      final pdfBytes = await _prescriptionService.downloadPrescriptionPDF(prescription.id);

      if (pdfBytes != null) {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/Prescription_${prescription.id.substring(0, 8)}.pdf');
        await file.writeAsBytes(pdfBytes);

        await Share.shareXFiles(
          [XFile(file.path)],
          text: 'Here is my prescription from Dr. ${prescription.doctorName}',
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not download PDF to share')),
          );
        }
      }
    } catch (e) {
      _logger.e('Error sharing prescription: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'My Prescriptions',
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
                  Icon(Icons.check_circle_outline, size: 20),
                  SizedBox(width: 8),
                  Text('Active'),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${activePrescriptions.length}',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 20),
                  SizedBox(width: 8),
                  Text('Expired'),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${expiredPrescriptions.length}',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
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
                        onPressed: _loadPrescriptions,
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    // Active Prescriptions Tab
                    activePrescriptions.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.assignment_outlined,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No active prescriptions',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadPrescriptions,
                            child: ListView.builder(
                              padding: EdgeInsets.all(12),
                              itemCount: activePrescriptions.length,
                              itemBuilder: (_, index) =>
                                  _buildPrescriptionCard(
                                activePrescriptions[index],
                                isActive: true,
                              ),
                            ),
                          ),
                    // Expired Prescriptions Tab
                    expiredPrescriptions.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No expired prescriptions',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadPrescriptions,
                            child: ListView.builder(
                              padding: EdgeInsets.all(12),
                              itemCount: expiredPrescriptions.length,
                              itemBuilder: (_, index) =>
                                  _buildPrescriptionCard(
                                expiredPrescriptions[index],
                                isActive: false,
                              ),
                            ),
                          ),
                  ],
                ),
    );
  }

  Widget _buildPrescriptionCard(Prescription prescription,
      {required bool isActive}) {
    final dateFormat = DateFormat('MMM d, yyyy');
    final issuedDate = prescription.issuedDate != null
        ? dateFormat.format(prescription.issuedDate!)
        : 'N/A';
    final expiryDate = prescription.expiryDate != null
        ? dateFormat.format(prescription.expiryDate!)
        : 'N/A';

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Prescription #${prescription.id.substring(0, 8)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  isActive ? Icons.check_circle : Icons.cancel,
                  size: 14,
                  color: isActive ? Colors.green : Colors.orange,
                ),
                SizedBox(width: 4),
                Text(
                  isActive ? 'Active' : 'Expired',
                  style: TextStyle(
                    fontSize: 12,
                    color: isActive ? Colors.green : Colors.orange,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  'Issued: $issuedDate',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        children: [
          Divider(height: 1),
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Doctor Info
                if (prescription.doctorName != null)
                  _buildInfoRow(
                    'Doctor',
                    prescription.doctorName!,
                    Icons.person,
                  ),
                SizedBox(height: 12),
                // Dates
                _buildInfoRow(
                  'Issued Date',
                  issuedDate,
                  Icons.calendar_today,
                ),
                SizedBox(height: 12),
                _buildInfoRow(
                  'Expiry Date',
                  expiryDate,
                  Icons.event_busy,
                ),
                SizedBox(height: 12),
                // Duration
                if (prescription.duration != null)
                  _buildInfoRow(
                    'Duration',
                    prescription.duration!,
                    Icons.schedule,
                  ),
                SizedBox(height: 16),
                // Medicines
                Text(
                  'Medicines',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                if (prescription.medicines != null &&
                    prescription.medicines!.isNotEmpty)
                  Column(
                    children: prescription.medicines!.map((med) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.medication,
                              size: 16,
                              color: Colors.blue,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    med.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (med.dosage != null)
                                    Text(
                                      med.dosage!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  )
                else
                  Text(
                    'No medicines listed',
                    style: TextStyle(color: Colors.grey),
                  ),
                if (prescription.notes != null && prescription.notes!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16),
                      Text(
                        'Notes',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        prescription.notes!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: 16),
                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () =>
                          _downloadPrescriptionPDF(prescription.id),
                      icon: Icon(Icons.download),
                      label: Text('Download PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _sharePrescription(prescription),
                      icon: Icon(Icons.share),
                      label: Text('Share'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
