import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme_config.dart';
import '../../config/naming_config.dart';

class AvailabilityModeScreen extends StatefulWidget {
  const AvailabilityModeScreen({super.key});

  @override
  State<AvailabilityModeScreen> createState() =>
      _AvailabilityModeScreenState();
}

class _AvailabilityModeScreenState extends State<AvailabilityModeScreen> {
  String _selectedMode = NamingConfig.live;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Availability Status',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ThemeConfig.textPrimary,
          ),
        ),
        elevation: 0,
        backgroundColor: ThemeConfig.surfaceColor,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Status
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ThemeConfig.borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Status',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: ThemeConfig.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _getStatusColor(_selectedMode),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _selectedMode,
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ThemeConfig.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            ),
            ),

            // Mode Selection
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Availability Mode',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ThemeConfig.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildModeCard(
                    NamingConfig.live,
                    'You are available for consultations now',
                    Icons.videocam,
                    Colors.green,
                    'Patients can book appointments with you. You will receive calls and chats in real-time.',
                  ),
                  const SizedBox(height: 12),
                  _buildModeCard(
                    NamingConfig.emergency,
                    'Available for emergency cases only',
                    Icons.emergency,
                    Colors.red,
                    'You will only receive emergency requests from patients. Regular consultations are not available.',
                  ),
                  const SizedBox(height: 12),
                  _buildModeCard(
                    NamingConfig.completelyOffline,
                    'Not available for consultations',
                    Icons.close_rounded,
                    ThemeConfig.textSecondary,
                    'Patients cannot reach you. You are invisible to all users. No notifications will be sent.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Status History
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status History',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ThemeConfig.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      return _buildHistoryCard(index);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCard(
    String mode,
    String subtitle,
    IconData icon,
    Color color,
    String description,
  ) {
    final isSelected = _selectedMode == mode;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedMode = mode);
        _showModeChangeDialog(context, mode);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : ThemeConfig.borderColor,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? color.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: isSelected ? 12 : 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ThemeConfig.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: color,
                    size: 24,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: color.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                description,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: ThemeConfig.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(int index) {
    final history = [
      {
        'mode': NamingConfig.live,
        'time': 'Today, 9:00 AM',
        'duration': '4 hours',
        'color': Colors.green,
      },
      {
        'mode': NamingConfig.emergency,
        'time': 'Today, 5:00 PM',
        'duration': '2 hours',
        'color': Colors.red,
      },
      {
        'mode': NamingConfig.live,
        'time': 'Yesterday, 10:00 AM',
        'duration': '8 hours',
        'color': Colors.green,
      },
      {
        'mode': NamingConfig.completelyOffline,
        'time': 'Yesterday, 6:00 PM',
        'duration': '3 hours',
        'color': ThemeConfig.textSecondary,
      },
      {
        'mode': NamingConfig.live,
        'time': '10 Dec 2024, 8:00 AM',
        'duration': '6 hours',
        'color': Colors.green,
      },
    ];

    final item = history[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ThemeConfig.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (item['color'] as Color).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              item['mode'] == NamingConfig.live
                  ? Icons.videocam
                  : item['mode'] == NamingConfig.emergency
                      ? Icons.emergency
                      : Icons.close_rounded,
              color: item['color'] as Color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['mode'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ThemeConfig.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item['time'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: ThemeConfig.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            item['duration'] as String,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: ThemeConfig.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String mode) {
    if (mode == NamingConfig.live) return Colors.green;
    if (mode == NamingConfig.emergency) return Colors.red;
    return ThemeConfig.textSecondary;
  }

  void _showModeChangeDialog(BuildContext context, String mode) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Change Status',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            color: ThemeConfig.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You are changing your status to:',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: ThemeConfig.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getStatusColor(mode).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                mode,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _getStatusColor(mode),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: ThemeConfig.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Status changed to $mode',
                    style: GoogleFonts.inter(color: Colors.white),
                  ),
                  backgroundColor: _getStatusColor(mode),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Confirm',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: ThemeConfig.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
