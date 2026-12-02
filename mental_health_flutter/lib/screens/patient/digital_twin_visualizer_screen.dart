import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DigitalTwinVisualizerScreen extends StatefulWidget {
  const DigitalTwinVisualizerScreen({super.key});

  @override
  State<DigitalTwinVisualizerScreen> createState() => _DigitalTwinVisualizerScreenState();
}

class _DigitalTwinVisualizerScreenState extends State<DigitalTwinVisualizerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Digital Emotional Twin', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Emotional Model in Real-Time',
              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340)),
            ),
            const SizedBox(height: 4),
            Text(
              'Continuously updated by your moods, chats, journals, sleep, and recovery history.',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            // Healing Tree Growth Card
            _buildVisualizerCard(
              title: 'Healing Tree Growth',
              value: '74.5% Healthy',
              icon: '🌳',
              color: const Color(0xFF27AE60),
              subtitle: 'Branches expanding with 14-day streak of meditation & positive notes.',
            ),
            const SizedBox(height: 14),

            // Hope Garden Blooms
            _buildVisualizerCard(
              title: 'Hope Garden',
              value: '12 Blossoms Active',
              icon: '🌸',
              color: const Color(0xFFE91E63),
              subtitle: '12 daily gratitude milestones unlocked this month.',
            ),
            const SizedBox(height: 14),

            // Stress Cloud Density
            _buildVisualizerCard(
              title: 'Stress Cloud',
              value: '22% Low Density',
              icon: '☁️',
              color: const Color(0xFF2980B9),
              subtitle: 'Stress levels reduced by 18% over the past 2 weeks.',
            ),
            const SizedBox(height: 14),

            // Energy River Flow
            _buildVisualizerCard(
              title: 'Energy River',
              value: '81% Strong Flow',
              icon: '🌊',
              color: const Color(0xFF00796B),
              subtitle: 'Optimal sleep duration (7.2h avg) supporting daily vitality.',
            ),
            const SizedBox(height: 14),

            // Confidence Sun Brightness
            _buildVisualizerCard(
              title: 'Confidence Sun',
              value: '78.5% Radiant',
              icon: '☀️',
              color: const Color(0xFFF39C12),
              subtitle: 'Consistent emotional resilience in self-talk reflections.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualizerCard({
    required String title,
    required String value,
    required String icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Text(icon, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                    Text(value, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade700, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
