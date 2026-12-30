import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AIExpertMatcherScreen extends StatefulWidget {
  const AIExpertMatcherScreen({super.key});

  @override
  State<AIExpertMatcherScreen> createState() => _AIExpertMatcherScreenState();
}

class _AIExpertMatcherScreenState extends State<AIExpertMatcherScreen> {
  final TextEditingController _happenedController = TextEditingController();
  final TextEditingController _worryController = TextEditingController();

  @override
  void dispose() {
    _happenedController.dispose();
    _worryController.dispose();
    super.dispose();
  }

  final List<Map<String, dynamic>> _matchedExperts = [
    {
      "name": "Dr. Ananya Sharma",
      "role": "Senior Clinical Psychologist",
      "experience": "10+ Yrs",
      "rating": 4.9,
      "fee": "₹800 / session",
      "match": "99% Match",
      "tag": "Expert in Anxiety & Overthinking"
    },
    {
      "name": "Dr. Rajesh Varma",
      "role": "Psychiatrist & MD",
      "experience": "14+ Yrs",
      "rating": 4.8,
      "fee": "₹1,200 / session",
      "match": "95% Match",
      "tag": "Specialist in Stress & Sleep"
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('AI Expert Matcher & Pre-Session Brief', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pre-Session Intake Box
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
                      const Icon(Icons.psychology, color: Color(0xFFFF6B35), size: 22),
                      const SizedBox(width: 8),
                      Text('AI Intake Interview', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('AI prepares a brief clinical summary so your doctor understands your situation before your session.', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
                  const SizedBox(height: 14),
                  Text('What problem are you facing?', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _happenedController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Having severe panic attacks & work stress...',
                      isDense: true,
                      filled: true,
                      fillColor: const Color(0xFFF7F8FC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('What worries you most right now?', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _worryController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Unable to sleep or focus on daily life...',
                      isDense: true,
                      filled: true,
                      fillColor: const Color(0xFFF7F8FC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('AI Expert Match ranking calculated!')),
                        );
                      },
                      child: Text('Generate AI Match & Clinical Brief', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Top Recommended Experts for You', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
            const SizedBox(height: 12),
            ..._matchedExperts.map((exp) => _buildExpertTile(exp)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildExpertTile(Map<String, dynamic> exp) {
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
              Text(exp["name"], style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: const Color(0xFF27AE60).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                child: Text(exp["match"], style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF27AE60))),
              ),
            ],
          ),
          Text('${exp["role"]} • ${exp["experience"]}', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade700)),
          const SizedBox(height: 6),
          Text(exp["tag"], style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFFF6B35), fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(exp["fee"], style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Selected ${exp["name"]} for consultation')),
                  );
                },
                child: Text('Book Session', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
