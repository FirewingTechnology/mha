import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HealingSpaceScreen extends StatefulWidget {
  const HealingSpaceScreen({super.key});

  @override
  State<HealingSpaceScreen> createState() => _HealingSpaceScreenState();
}

class _HealingSpaceScreenState extends State<HealingSpaceScreen> {
  int _selectedEnvIndex = 0;

  final List<Map<String, dynamic>> _environments = [
    {"name": "Sunrise Harmony", "emoji": "🌅", "colors": [Color(0xFFFFE8D6), Color(0xFFFFB5A7)]},
    {"name": "Pine Forest Calm", "emoji": "🌲", "colors": [Color(0xFFD8F3DC), Color(0xFF95D5B2)]},
    {"name": "Mountain Peak", "emoji": "🏔️", "colors": [Color(0xFFE0AAFF), Color(0xFFC77DFF)]},
    {"name": "Ocean Waves", "emoji": "🌊", "colors": [Color(0xFFCAF0F8), Color(0xFF90E0EF)]},
    {"name": "Zen Temple", "emoji": "⛩️", "colors": [Color(0xFFFDF0D5), Color(0xFFF6BD60)]},
    {"name": "Cherry Blossom", "emoji": "🌸", "colors": [Color(0xFFFFCCD5), Color(0xFFFFB3C1)]},
    {"name": "Lavender Field", "emoji": "🪻", "colors": [Color(0xFFE2ACEF), Color(0xFFBE95C4)]},
    {"name": "Cozy Fireplace", "emoji": "🔥", "colors": [Color(0xFFFFD000), Color(0xFFFF7B00)]},
    {"name": "Starlight Night", "emoji": "🌌", "colors": [Color(0xFF10002B), Color(0xFF240046)]},
  ];

  @override
  Widget build(BuildContext context) {
    final currentEnv = _environments[_selectedEnvIndex];
    final List<Color> bgColors = (currentEnv["colors"] as List).cast<Color>();

    return Scaffold(
      body: Stack(
        children: [
          // Dynamic Nature Environment Gradient Background
          AnimatedContainer(
            duration: const Duration(seconds: 1),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: bgColors,
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Color(0xFF1A2340)),
                      ),
                      Text(
                        currentEnv["name"],
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A2340),
                        ),
                      ),
                      const Icon(Icons.filter_vintage_rounded, color: Color(0xFFFF6B35)),
                    ],
                  ),
                ),
                const Spacer(),
                // Environment Selector Cards
                Container(
                  height: 120,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: _environments.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final env = _environments[index];
                      final isSelected = _selectedEnvIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedEnvIndex = index),
                        child: Container(
                          width: 100,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFFF6B35) : Colors.transparent,
                              width: 2.0,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(env["emoji"], style: const TextStyle(fontSize: 28)),
                              const SizedBox(height: 6),
                              Text(
                                env["name"],
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: const Color(0xFF1A2340),
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
