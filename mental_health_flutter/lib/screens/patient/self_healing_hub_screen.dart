import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SelfHealingHubScreen extends StatefulWidget {
  const SelfHealingHubScreen({super.key});

  @override
  State<SelfHealingHubScreen> createState() => _SelfHealingHubScreenState();
}

class _SelfHealingHubScreenState extends State<SelfHealingHubScreen> {
  String _selectedCategory = "All";
  final List<String> _categories = ["All", "Breathing", "Grounding", "Sleep", "Focus", "Relaxation", "Positivity"];

  final List<Map<String, dynamic>> _activities = [
    {"id": "1", "title": "4-7-8 Deep Breathing", "category": "Breathing", "duration": "3 min", "icon": "🌬️", "color": const Color(0xFFFF6B35)},
    {"id": "2", "title": "5-4-3-2-1 Grounding", "category": "Grounding", "duration": "5 min", "icon": "🖐️", "color": const Color(0xFF9B59B6)},
    {"id": "3", "title": "Full Body Scan Meditation", "category": "Relaxation", "duration": "10 min", "icon": "🧘", "color": const Color(0xFF27AE60)},
    {"id": "4", "title": "Gentle Rain Sleep Audio", "category": "Sleep", "duration": "15 min", "icon": "🌧️", "color": const Color(0xFF2980B9)},
    {"id": "5", "title": "Pomodoro Focus Timer", "category": "Focus", "duration": "25 min", "icon": "⏱️", "color": const Color(0xFFE67E22)},
    {"id": "6", "title": "Color Therapy Visualizer", "category": "Relaxation", "duration": "5 min", "icon": "🎨", "color": const Color(0xFFE91E63)},
    {"id": "7", "title": "Stress Ball Simulator", "category": "Relaxation", "duration": "2 min", "icon": "🟡", "color": const Color(0xFFF39C12)},
    {"id": "8", "title": "Gratitude Cards Deck", "category": "Positivity", "duration": "3 min", "icon": "✨", "color": const Color(0xFF1ABC9C)},
    {"id": "9", "title": "Sunlight & Water Reminder", "category": "Wellness", "duration": "1 min", "icon": "☀️", "color": const Color(0xFF3498DB)},
    {"id": "10", "title": "Hope Stories Reading", "category": "Positivity", "duration": "5 min", "icon": "📖", "color": const Color(0xFF8E44AD)},
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedCategory == "All"
        ? _activities
        : _activities.where((a) => a["category"] == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('50+ Self Healing Activities Hub', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: Column(
        children: [
          // Category Chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat, style: GoogleFonts.inter(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? Colors.white : const Color(0xFF1A2340))),
                  selected: isSelected,
                  selectedColor: const Color(0xFFFF6B35),
                  backgroundColor: Colors.white,
                  onSelected: (val) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final act = filtered[index];
                return _buildActivityCard(act);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(Map<String, dynamic> act) {
    final Color color = act["color"] as Color;
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Starting ${act["title"]} session...')),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(act["icon"], style: const TextStyle(fontSize: 26)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                  child: Text(act["duration"], style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: color)),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(act["title"], style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340)), maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(act["category"], style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
