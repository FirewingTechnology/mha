import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EmotionMusicPlayerScreen extends StatefulWidget {
  const EmotionMusicPlayerScreen({super.key});

  @override
  State<EmotionMusicPlayerScreen> createState() => _EmotionMusicPlayerScreenState();
}

class _EmotionMusicPlayerScreenState extends State<EmotionMusicPlayerScreen> {
  bool _isPlaying = false;
  int _selectedTrackIndex = 0;

  final List<Map<String, dynamic>> _tracks = [
    {"title": "528Hz Solfeggio Transformation", "category": "Healing Frequencies", "duration": "20 min", "icon": "🎵"},
    {"title": "Gentle Forest Rain & Thunder", "category": "Nature Ambient", "duration": "30 min", "icon": "🌧️"},
    {"title": "Ocean Waves Deep Calm", "category": "Nature Ambient", "duration": "45 min", "icon": "🌊"},
    {"title": "Soft Acoustic Piano for Peace", "category": "Ambient Piano", "duration": "15 min", "icon": "🎹"},
    {"title": "432Hz Miracle Mind Cleansing Tone", "category": "Healing Frequencies", "duration": "25 min", "icon": "✨"},
  ];

  @override
  Widget build(BuildContext context) {
    final currentTrack = _tracks[_selectedTrackIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Adaptive Emotion Music Engine', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: Column(
        children: [
          // Player Box
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [BoxShadow(color: const Color(0xFF6A11CB).withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            child: Column(
              children: [
                Text(currentTrack["icon"], style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                Text(currentTrack["title"], style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
                Text(currentTrack["category"], style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedTrackIndex = (_selectedTrackIndex - 1 + _tracks.length) % _tracks.length;
                        });
                      },
                      icon: const Icon(Icons.skip_previous, color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 20),
                    FloatingActionButton(
                      onPressed: () => setState(() => _isPlaying = !_isPlaying),
                      backgroundColor: Colors.white,
                      child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: const Color(0xFF6A11CB), size: 32),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedTrackIndex = (_selectedTrackIndex + 1) % _tracks.length;
                        });
                      },
                      icon: const Icon(Icons.skip_next, color: Colors.white, size: 32),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Available Healing Frequencies & Streams', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _tracks.length,
              itemBuilder: (context, index) {
                final trk = _tracks[index];
                final isSelected = _selectedTrackIndex == index;
                return ListTile(
                  tileColor: isSelected ? const Color(0xFFFF6B35).withValues(alpha: 0.1) : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  leading: Text(trk["icon"], style: const TextStyle(fontSize: 24)),
                  title: Text(trk["title"], style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text(trk["category"], style: GoogleFonts.inter(fontSize: 11, color: Colors.grey)),
                  trailing: Text(trk["duration"], style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold)),
                  onTap: () {
                    setState(() {
                      _selectedTrackIndex = index;
                      _isPlaying = true;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
