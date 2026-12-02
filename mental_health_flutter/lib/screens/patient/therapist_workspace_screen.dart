import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TherapistWorkspaceScreen extends StatefulWidget {
  const TherapistWorkspaceScreen({super.key});

  @override
  State<TherapistWorkspaceScreen> createState() => _TherapistWorkspaceScreenState();
}

class _TherapistWorkspaceScreenState extends State<TherapistWorkspaceScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Therapist Intelligence Briefing', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Patient Header Brief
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFFF6B35),
                            child: Text('AM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Amol Londhe', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                              Text('Session Today at 4:00 PM', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFF27AE60).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                        child: Text('Risk: Low', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF27AE60))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text('Clinical Summary Brief', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                  const SizedBox(height: 6),
                  Text(
                    'Patient reported workplace deadline stress and sleep disturbances over the past 14 days. Responding well to 4-7-8 breathing exercises and daily gratitude journaling.',
                    style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade700, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Assessment Scores Summary', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildScoreTile('PHQ-9', '12 (Mild)', const Color(0xFFFF6B35))),
                const SizedBox(width: 10),
                Expanded(child: _buildScoreTile('GAD-7', '9 (Mild)', const Color(0xFF9B59B6))),
                const SizedBox(width: 10),
                Expanded(child: _buildScoreTile('DASS-21', '14 (Moderate)', const Color(0xFF2980B9))),
              ],
            ),
            const SizedBox(height: 20),
            Text('Suggested Discussion Topics', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
            const SizedBox(height: 10),
            _buildTopicTile('Cognitive Reframing for Deadline Stress', 'Discuss strategies for boundary setting at work.'),
            _buildTopicTile('Evening Screen Time & Sleep Hygiene', 'Review evening screen detachment routine prior to 10 PM.'),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreTile(String title, String val, Color c) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(val, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: c)),
        ],
      ),
    );
  }

  Widget _buildTopicTile(String title, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: Color(0xFFFF6B35), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                Text(desc, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
