import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AnonymousHealingCommunityScreen extends StatefulWidget {
  const AnonymousHealingCommunityScreen({super.key});

  @override
  State<AnonymousHealingCommunityScreen> createState() => _AnonymousHealingCommunityScreenState();
}

class _AnonymousHealingCommunityScreenState extends State<AnonymousHealingCommunityScreen> {
  String _selectedChannel = "Anxiety & Stress";
  final List<String> _channels = [
    "Anxiety & Stress", "Depression Support", "Breakup & Heartbreak",
    "Marriage & Relationship", "Students Corner", "Career & Work Stress",
    "Women's Safe Space", "Men's Mental Health", "Teenagers Healing"
  ];

  final List<Map<String, dynamic>> _posts = [
    {
      "alias": "Anonymous Hope",
      "avatar": "🕊️",
      "time": "12m ago",
      "channel": "Anxiety & Stress",
      "content": "To anyone having a panic attack right now: please place one hand on your chest and take 4 deep breaths. You will get through this.",
      "likes": 24,
      "supports": 18
    },
    {
      "alias": "Silent Warrior",
      "avatar": "🛡️",
      "time": "1h ago",
      "channel": "Depression Support",
      "content": "Finally went out for a 10 minute walk today after weeks of feeling trapped. Small victories matter!",
      "likes": 42,
      "supports": 35
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Anonymous Healing Community', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: Column(
        children: [
          // Channel selector
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _channels.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final ch = _channels[index];
                final isSelected = _selectedChannel == ch;
                return ChoiceChip(
                  label: Text(ch, style: GoogleFonts.inter(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? Colors.white : const Color(0xFF1A2340))),
                  selected: isSelected,
                  selectedColor: const Color(0xFFFF6B35),
                  backgroundColor: Colors.white,
                  onSelected: (val) => setState(() => _selectedChannel = ch),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _posts.length,
              itemBuilder: (context, index) {
                return _buildPostCard(_posts[index]);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF6B35),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Anonymous post creation opened...')),
          );
        },
        icon: const Icon(Icons.edit_note, color: Colors.white),
        label: Text('Share Anonymously', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
              Text(p["avatar"], style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p["alias"], style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                  Text('${p["channel"]} • ${p["time"]}', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(p["content"], style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade800, height: 1.4)),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border, size: 18, color: Colors.red)),
              Text('${p["likes"]}', style: GoogleFonts.inter(fontSize: 12)),
              const SizedBox(width: 16),
              IconButton(onPressed: () {}, icon: const Icon(Icons.handshake_outlined, size: 18, color: Color(0xFFFF6B35))),
              Text('${p["supports"]} Supportive Hugs', style: GoogleFonts.inter(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
