import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AIJournalScreen extends StatefulWidget {
  const AIJournalScreen({super.key});

  @override
  State<AIJournalScreen> createState() => _AIJournalScreenState();
}

class _AIJournalScreenState extends State<AIJournalScreen> {
  final TextEditingController _journalController = TextEditingController();
  final List<String> _gratitudeTags = [];
  final TextEditingController _gratitudeInput = TextEditingController();

  final List<Map<String, dynamic>> _journalEntries = [
    {
      "date": "Today, 8:30 AM",
      "title": "Morning Affirmations & Peace",
      "content": "Felt a lot calmer after the 4-7-8 breathing session. Worked on reframing negative thoughts.",
      "sentiment": "Positive",
      "emotion": "Calmness",
      "gratitude": ["Fresh air", "Family health", "Inner strength"]
    },
    {
      "date": "Yesterday, 10:15 PM",
      "title": "Unpacking Work Overthink",
      "content": "Was feeling overwhelmed with deadline pressure, but talking to Nivara AI helped ground me.",
      "sentiment": "Reflective",
      "emotion": "Overthinking Relief",
      "gratitude": ["Progress made", "Good tea"]
    }
  ];

  void _addJournalEntry() {
    if (_journalController.text.trim().isEmpty) return;
    setState(() {
      _journalEntries.insert(0, {
        "date": "Just Now",
        "title": "Daily Reflection",
        "content": _journalController.text.trim(),
        "sentiment": "Analyzed by AI",
        "emotion": "Emotional Release",
        "gratitude": List<String>.from(_gratitudeTags)
      });
      _journalController.clear();
      _gratitudeTags.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('AI Journal entry saved & analyzed!')),
    );
  }

  @override
  void dispose() {
    _journalController.dispose();
    _gratitudeInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('AI Emotional Journal', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // New Entry Box
            Container(
              padding: const EdgeInsets.all(18),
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
                      const Icon(Icons.auto_awesome, color: Color(0xFFFF6B35), size: 20),
                      const SizedBox(width: 8),
                      Text('Express Your Feelings', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF1A2340))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _journalController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'What\'s on your mind today? Write or speak freely...',
                      hintStyle: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade400),
                      filled: true,
                      fillColor: const Color(0xFFF7F8FC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Gratitude List Tags
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _gratitudeInput,
                          decoration: InputDecoration(
                            hintText: 'Add a gratitude note...',
                            hintStyle: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            filled: true,
                            fillColor: const Color(0xFFF7F8FC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          if (_gratitudeInput.text.trim().isNotEmpty) {
                            setState(() {
                              _gratitudeTags.add(_gratitudeInput.text.trim());
                              _gratitudeInput.clear();
                            });
                          }
                        },
                        icon: const Icon(Icons.add_circle, color: Color(0xFFFF6B35)),
                      ),
                    ],
                  ),
                  if (_gratitudeTags.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      children: _gratitudeTags.map((g) => Chip(
                        label: Text('✨ $g', style: GoogleFonts.inter(fontSize: 11)),
                        backgroundColor: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                      )).toList(),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _addJournalEntry,
                      icon: const Icon(Icons.psychology, color: Colors.white),
                      label: Text('Save & AI Analyze', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Past Emotional Entries', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
            const SizedBox(height: 12),
            ..._journalEntries.map((e) => _buildEntryCard(e)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryCard(Map<String, dynamic> entry) {
    final List<String> gratitude = entry["gratitude"] as List<String>;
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(entry["date"], style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF27AE60).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(entry["sentiment"], style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFF27AE60))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(entry["title"], style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
          const SizedBox(height: 4),
          Text(entry["content"], style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade700)),
          if (gratitude.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: gratitude.map((g) => Text('✨ $g', style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFFF6B35)))).toList(),
            ),
          ]
        ],
      ),
    );
  }
}
