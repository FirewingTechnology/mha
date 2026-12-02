import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RecoveryJourneyScreen extends StatefulWidget {
  const RecoveryJourneyScreen({super.key});

  @override
  State<RecoveryJourneyScreen> createState() => _RecoveryJourneyScreenState();
}

class _RecoveryJourneyScreenState extends State<RecoveryJourneyScreen> {
  final List<Map<String, dynamic>> _milestones = [
    {"day": "Day 1", "title": "First Step to Peace", "completed": true, "badge": "🌱 Hope Badge"},
    {"day": "Day 5", "title": "Emotional Release", "completed": true, "badge": "🧘 Calm Badge"},
    {"day": "Day 12", "title": "Inner Resilience", "completed": true, "badge": "🛡️ Resilience Badge"},
    {"day": "Day 30", "title": "Mind Master", "completed": false, "badge": "🌟 Growth Badge"},
    {"day": "Day 90", "title": "Sustained Healing", "completed": false, "badge": "👑 Mastery Badge"},
    {"day": "Day 365", "title": "Total Transformation", "completed": false, "badge": "🏆 Phoenix Badge"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Recovery & Healing Timeline', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Overall Recovery Gauge Box
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  colors: [Color(0xFF27AE60), Color(0xFF11998E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [BoxShadow(color: const Color(0xFF11998E).withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 5))],
              ),
              child: Column(
                children: [
                  Text('Overall Recovery Score', style: GoogleFonts.inter(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Text('68.5%', style: GoogleFonts.inter(fontSize: 42, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('Day 14 of Your Healing Journey', style: GoogleFonts.inter(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMetricItem('Meditation', '5 Days'),
                      _buildMetricItem('Sleep', '7.2 Hrs'),
                      _buildMetricItem('Journal', '7 Days'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Healing Roadmap', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
            ),
            const SizedBox(height: 16),
            ..._milestones.map((m) => _buildMilestoneTile(m)),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String title, String val) {
    return Column(
      children: [
        Text(val, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(title, style: GoogleFonts.inter(fontSize: 11, color: Colors.white70)),
      ],
    );
  }

  Widget _buildMilestoneTile(Map<String, dynamic> m) {
    final bool isCompleted = m["completed"];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isCompleted ? const Color(0xFF27AE60) : Colors.grey.shade300, width: isCompleted ? 1.5 : 1.0),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isCompleted ? const Color(0xFF27AE60).withValues(alpha: 0.12) : Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isCompleted ? const Color(0xFF27AE60) : Colors.grey,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(m["day"], style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: isCompleted ? const Color(0xFF27AE60) : Colors.grey)),
                    Text(m["badge"], style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
                Text(m["title"], style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
