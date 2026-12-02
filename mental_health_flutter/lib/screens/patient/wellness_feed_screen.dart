import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WellnessFeedScreen extends StatefulWidget {
  const WellnessFeedScreen({super.key});

  @override
  State<WellnessFeedScreen> createState() => _WellnessFeedScreenState();
}

class _WellnessFeedScreenState extends State<WellnessFeedScreen> {
  final List<Map<String, dynamic>> _feedItems = [
    {
      "type": "Quote",
      "title": "Daily Hope & Affirmation",
      "content": "\"Peace is not the absence of stress, but the presence of self-compassion within it.\"",
      "icon": "✨",
      "color": const Color(0xFFFF6B35)
    },
    {
      "type": "Exercise",
      "title": "4-7-8 Breathing for Immediate Calm",
      "content": "A 3-minute guided vagus nerve stimulation technique.",
      "duration": "3 min",
      "icon": "🌬️",
      "color": const Color(0xFF9B59B6)
    },
    {
      "type": "Article",
      "title": "Unpacking Overthinking: How to Quiet Nighttime Anxiety",
      "content": "Clinical advice by Dr. Ananya Sharma on nighttime cognitive reframing.",
      "duration": "4 min read",
      "icon": "📖",
      "color": const Color(0xFF2980B9)
    },
    {
      "type": "Podcast",
      "title": "The Healing Power of Grounding Exercises",
      "content": "Nivara Wellness Studio episode on somatic anxiety release.",
      "duration": "12 min",
      "icon": "🎧",
      "color": const Color(0xFF27AE60)
    },
    {
      "type": "Music",
      "title": "528Hz Solfeggio Deep Calm Frequency",
      "content": "Harmonic acoustic frequencies designed for stress reduction.",
      "duration": "20 min",
      "icon": "🎵",
      "color": const Color(0xFFE67E22)
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('AI Personalized Wellness Feed', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _feedItems.length,
        itemBuilder: (context, index) {
          final item = _feedItems[index];
          return _buildFeedCard(item);
        },
      ),
    );
  }

  Widget _buildFeedCard(Map<String, dynamic> item) {
    final Color color = item["color"] as Color;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: 0.25)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(item["icon"], style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(item["type"], style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
                  ),
                ],
              ),
              if (item.containsKey("duration"))
                Text(item["duration"], style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 10),
          Text(item["title"], style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
          const SizedBox(height: 4),
          Text(item["content"], style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade700, height: 1.4)),
        ],
      ),
    );
  }
}
