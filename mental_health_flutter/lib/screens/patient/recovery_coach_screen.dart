import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RecoveryCoachScreen extends StatefulWidget {
  const RecoveryCoachScreen({super.key});

  @override
  State<RecoveryCoachScreen> createState() => _RecoveryCoachScreenState();
}

class _RecoveryCoachScreenState extends State<RecoveryCoachScreen> {
  final Map<String, List<Map<String, dynamic>>> _tasks = {
    "Morning": [
      {"id": "m1", "title": "5 Min Morning Sunlight & Stretch", "icon": "☀️", "xp": 20, "completed": true},
      {"id": "m2", "title": "4-7-8 Breathing Session", "icon": "🌬️", "xp": 15, "completed": true},
      {"id": "m3", "title": "Hydration (500ml Water)", "icon": "💧", "xp": 10, "completed": true},
    ],
    "Afternoon": [
      {"id": "a1", "title": "15 Min Mindful Walk", "icon": "🚶", "xp": 25, "completed": false},
      {"id": "a2", "title": "Pomodoro Focus Reset", "icon": "⏱️", "xp": 20, "completed": false},
    ],
    "Evening": [
      {"id": "e1", "title": "Gratitude Journal Note", "icon": "✨", "xp": 20, "completed": false},
      {"id": "e2", "title": "AI Emotional Check-in", "icon": "🤖", "xp": 15, "completed": false},
    ],
    "Night": [
      {"id": "n1", "title": "Gentle Rain Sleep Audio", "icon": "🌧️", "xp": 25, "completed": false},
      {"id": "n2", "title": "Digital Detox (Screen Off 10 PM)", "icon": "📱", "xp": 30, "completed": false},
    ]
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Daily Recovery Coach', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Header Box
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFF8E53)],
                ),
                boxShadow: [BoxShadow(color: const Color(0xFFFF6B35).withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  const Icon(Icons.stars, color: Colors.white, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Today\'s Healing Plan', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                        Text('45 / 175 Healing XP Earned • 8 Day Streak 🔥', style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withValues(alpha: 0.9))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ..._tasks.entries.map((entry) => _buildSection(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String timeOfDay, List<Map<String, dynamic>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(timeOfDay, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        const SizedBox(height: 10),
        ...items.map((task) => _buildTaskTile(task)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTaskTile(Map<String, dynamic> task) {
    final bool completed = task["completed"];
    return GestureDetector(
      onTap: () {
        setState(() => task["completed"] = !completed);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(task["completed"] ? 'Task completed! +${task["xp"]} XP' : 'Task uncompleted')),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: completed ? const Color(0xFF27AE60) : Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Text(task["icon"], style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                task["title"],
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: completed ? Colors.grey : const Color(0xFF1A2340),
                  decoration: completed ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('+${task["xp"]} XP', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFFFF6B35))),
            ),
            const SizedBox(width: 8),
            Icon(
              completed ? Icons.check_circle : Icons.radio_button_unchecked,
              color: completed ? const Color(0xFF27AE60) : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
