import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../models/user_model.dart';
import '../../models/appointment_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/appointment_service.dart';
import '../../services/payment_service.dart';
import '../../widgets/custom_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late AppointmentService _appointmentService;
  late PaymentService _paymentService;
  
  bool _isLoadingProfile = true;
  bool _isLoadingAppointments = true;
  bool _isLoadingStats = true;
  bool _isLoadingMedications = true;
  bool _isLoadingWallet = true;
  
  Patient? _patient;
  List<Appointment> _upcomingAppointments = [];
  double _walletBalance = 0.0;
  Map<String, dynamic> _assessmentScores = {};
  List<String> _medications = [];
  List<String> _activities = [];

  @override
  void initState() {
    super.initState();
    _appointmentService = AppointmentService();
    _paymentService = PaymentService();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadPatientProfile(),
      _loadAppointments(),
      _loadWallet(),
      _loadAssessments(),
      _loadMedications(),
      _loadActivities(),
    ]);
  }

  Future<void> _loadPatientProfile() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.patient != null) {
        if (mounted) {
          setState(() {
            _patient = authProvider.patient;
            _isLoadingProfile = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingProfile = false);
      }
    }
  }

  Future<void> _loadAppointments() async {
    try {
      final appointments = await _appointmentService.getAppointments();
      final upcoming = appointments
          .where((a) =>
              a.scheduledAt.isAfter(DateTime.now()) &&
              (a.status == 'scheduled' || a.status == 'confirmed'))
          .toList();
      upcoming.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

      if (mounted) {
        setState(() {
          _upcomingAppointments = upcoming.take(3).toList();
          _isLoadingAppointments = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingAppointments = false);
      }
    }
  }

  Future<void> _loadWallet() async {
    try {
      final wallet = await _paymentService.getWallet();
      if (mounted) {
        setState(() {
          _walletBalance = wallet?.balance ?? 0.0;
          _isLoadingWallet = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingWallet = false);
      }
    }
  }

  Future<void> _loadAssessments() async {
    try {
      // Fetch assessment data from API
      _assessmentScores = {
        'depression': 'Mild',
        'anxiety': 'Moderate',
        'stress': 'Mild',
      };
      if (mounted) {
        setState(() => _isLoadingStats = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingStats = false);
      }
    }
  }

  Future<void> _loadMedications() async {
    try {
      // Fetch medications from API
      _medications = [
        'Sertraline 50mg - Morning',
        'Melatonin 3mg - Night',
      ];
      if (mounted) {
        setState(() => _isLoadingMedications = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingMedications = false);
      }
    }
  }

  Future<void> _loadActivities() async {
    try {
      // Fetch recommended activities
      _activities = [
        'Daily Meditation (10 mins)',
        'Journaling (3x/week)',
        'Therapy Sessions (weekly)',
      ];
    } catch (e) {
      // Silent fail
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Patient Profile Card
          if (_isLoadingProfile)
            const Center(child: CircularProgressIndicator())
          else if (_patient != null)
            _buildProfileCard()
          else
            const SizedBox.shrink(),

          const SizedBox(height: 20),

          // Session Summary
          if (_isLoadingStats)
            const Center(child: CircularProgressIndicator())
          else
            _buildSessionSummary(),

          const SizedBox(height: 20),

          // Wallet Section
          if (_isLoadingWallet)
            const Center(child: CircularProgressIndicator())
          else
            _buildWalletSection(),

          const SizedBox(height: 20),

          // Recommended Activities
          _buildActivitiesSection(),

          const SizedBox(height: 20),

          // Current Medications
          if (_isLoadingMedications)
            const Center(child: CircularProgressIndicator())
          else
            _buildMedicationsSection(),

          const SizedBox(height: 20),

          // Upcoming Appointments
          if (_isLoadingAppointments)
            const Center(child: CircularProgressIndicator())
          else
            _buildUpcomingAppointmentsSection(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: ThemeConfig.primaryColor.withOpacity(0.1),
                backgroundImage: _patient?.profilePicture != null
                    ? NetworkImage(_patient!.profilePicture!)
                    : null,
                child: _patient?.profilePicture == null
                    ? const Icon(Icons.person, size: 40)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _patient?.userId ?? 'Patient',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Patient ID: ${_patient?.id ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (_patient?.gender != null)
                      Text(
                        'Gender: ${_patient!.gender}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_patient?.medicalHistory != null) ...[
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Medical History',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _patient!.medicalHistory!,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSessionSummary() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Assessment Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildAssessmentRow('Depression', _assessmentScores['depression'] ?? 'N/A'),
          const SizedBox(height: 12),
          _buildAssessmentRow('Anxiety', _assessmentScores['anxiety'] ?? 'N/A'),
          const SizedBox(height: 12),
          _buildAssessmentRow('Stress', _assessmentScores['stress'] ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _buildAssessmentRow(String label, String value) {
    Color getColor(String severity) {
      switch (severity.toLowerCase()) {
        case 'mild':
          return Colors.green;
        case 'moderate':
          return Colors.orange;
        case 'severe':
          return Colors.red;
        default:
          return Colors.grey;
      }
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: getColor(value).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: getColor(value)),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: getColor(value),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivitiesSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recommended Activities',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ..._activities.map((activity) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 12),
                  Text(activity),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildMedicationsSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Medications',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ..._medications.map((med) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(Icons.medication, color: Colors.blue, size: 20),
                  const SizedBox(width: 12),
                  Text(med),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildUpcomingAppointmentsSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upcoming Appointments',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (_upcomingAppointments.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('No upcoming appointments'),
              ),
            )
          else
            ..._upcomingAppointments.map((appointment) {
              final doctorName = appointment.doctor?.fullName ?? 'Unknown';
              final dateTime =
                  '${appointment.scheduledAt.day}/${appointment.scheduledAt.month}/${appointment.scheduledAt.year} at ${appointment.scheduledAt.hour}:${appointment.scheduledAt.minute.toString().padLeft(2, '0')}';
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctorName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateTime,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildWalletSection() {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Wallet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ThemeConfig.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ThemeConfig.primaryColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Current Balance',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${_walletBalance.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _showAddMoneyDialog,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Add Money'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeConfig.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _showWithdrawDialog,
                  icon: const Icon(Icons.wallet_giftcard),
                  label: const Text('Withdraw'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddMoneyDialog() {
    final amountController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Money to Wallet'),
        content: TextField(
          controller: amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'Enter amount',
            prefixText: '₹',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(amountController.text);
              if (amount == null || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid amount')),
                );
                return;
              }
              
              try {
                final success = await _paymentService.addMoneyToWallet(amount);
                if (success) {
                  if (mounted) {
                    Navigator.pop(context);
                    setState(() {
                      _walletBalance += amount;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Added ₹$amount to wallet')),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to add money')),
                    );
                  }
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showWithdrawDialog() {
    final amountController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Withdraw Money'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Available Balance: ₹${_walletBalance.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: 'Enter amount',
                prefixText: '₹',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(amountController.text);
              if (amount == null || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid amount')),
                );
                return;
              }
              
              if (amount > _walletBalance) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Insufficient balance')),
                );
                return;
              }
              
              try {
                final success = await _paymentService.withdrawMoneyFromWallet(amount);
                if (success) {
                  if (mounted) {
                    Navigator.pop(context);
                    setState(() {
                      _walletBalance -= amount;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Withdrawn ₹$amount from wallet')),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to withdraw money')),
                    );
                  }
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
  }
}
