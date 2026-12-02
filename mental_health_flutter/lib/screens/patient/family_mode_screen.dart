import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FamilyModeScreen extends StatefulWidget {
  const FamilyModeScreen({super.key});

  @override
  State<FamilyModeScreen> createState() => _FamilyModeScreenState();
}

class _FamilyModeScreenState extends State<FamilyModeScreen> {
  bool _shareMilestones = true;
  bool _shareCrisisAlerts = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Consent-Based Family Mode', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 5))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.family_restroom, color: Color(0xFFFF6B35), size: 24),
                      const SizedBox(width: 10),
                      Text('Consent & Privacy Controls', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Choose what wellness updates to share with trusted family members. Private journal contents are NEVER shared.', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    activeThumbColor: const Color(0xFFFF6B35),
                    title: Text('Share Recovery Milestones', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: Text('e.g. 7-Day Meditation streaks & badge unlocks', style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
                    value: _shareMilestones,
                    onChanged: (val) => setState(() => _shareMilestones = val),
                  ),
                  const Divider(),
                  SwitchListTile(
                    activeThumbColor: const Color(0xFFFF6B35),
                    title: Text('Share Emergency Crisis Alerts', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: Text('Notify trusted contacts if high-level crisis risk is detected', style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
                    value: _shareCrisisAlerts,
                    onChanged: (val) => setState(() => _shareCrisisAlerts = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Encouragement Notes from Family', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
            const SizedBox(height: 12),
            _buildEncouragementCard('Mom', 'We are so proud of your dedication to healing. Take it one day at a time! ❤️'),
            _buildEncouragementCard('Brother', 'Rooting for you always! You are stronger than you think. 💪'),
          ],
        ),
      ),
    );
  }

  Widget _buildEncouragementCard(String sender, String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.favorite, color: Color(0xFFFF6B35), size: 18),
              const SizedBox(width: 6),
              Text(sender, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
            ],
          ),
          const SizedBox(height: 6),
          Text(message, style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade800, height: 1.4)),
        ],
      ),
    );
  }
}
