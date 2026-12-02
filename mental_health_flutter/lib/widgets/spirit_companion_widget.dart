import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SpiritCompanionWidget extends StatefulWidget {
  final double recoveryScore;

  const SpiritCompanionWidget({
    super.key,
    this.recoveryScore = 68.5,
  });

  @override
  State<SpiritCompanionWidget> createState() => _SpiritCompanionWidgetState();
}

class _SpiritCompanionWidgetState extends State<SpiritCompanionWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  int _selectedFormIndex = 4; // Glow Orb default

  final List<Map<String, dynamic>> _forms = [
    {"name": "Firefly", "icon": "🪲", "unlockedAt": 10},
    {"name": "Butterfly", "icon": "🦋", "unlockedAt": 30},
    {"name": "Lotus Spirit", "icon": "🪷", "unlockedAt": 50},
    {"name": "Hummingbird", "icon": "🐦", "unlockedAt": 65},
    {"name": "Glow Orb", "icon": "🔮", "unlockedAt": 0},
    {"name": "Phoenix Feather", "icon": "🪶", "unlockedAt": 85},
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentForm = _forms[_selectedFormIndex];

    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        final floatOffset = _animController.value * 8.0;
        return GestureDetector(
          onTap: _showSpiritSelectionSheet,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B35).withValues(alpha: 0.15),
                  const Color(0xFF6A11CB).withValues(alpha: 0.10)
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: const Color(0xFFFF6B35).withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Transform.translate(
                  offset: Offset(0, -floatOffset),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6B35).withValues(alpha: 0.4),
                          blurRadius: 15 + (_animController.value * 10),
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Text(
                      currentForm["icon"],
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            currentForm["name"],
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1A2340),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF27AE60).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Lvl 3 Spirit',
                              style: GoogleFonts.inter(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF27AE60),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Evolves as your healing score increases. Tap to change form.',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.tune_rounded, color: Color(0xFFFF6B35), size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSpiritSelectionSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Your Spirit Companion',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A2340),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your spirit companion grows & evolves alongside your healing progress.',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.1,
                ),
                itemCount: _forms.length,
                itemBuilder: (context, idx) {
                  final f = _forms[idx];
                  final bool unlocked = widget.recoveryScore >= (f["unlockedAt"] as int);
                  final bool selected = _selectedFormIndex == idx;
                  return GestureDetector(
                    onTap: unlocked ? () {
                      setState(() => _selectedFormIndex = idx);
                      Navigator.pop(context);
                    } : null,
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFFFF6B35).withValues(alpha: 0.12) : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? const Color(0xFFFF6B35) : (unlocked ? Colors.grey.shade300 : Colors.transparent),
                          width: selected ? 2.0 : 1.0,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(unlocked ? f["icon"] : '🔒', style: TextStyle(fontSize: unlocked ? 26 : 20)),
                          const SizedBox(height: 4),
                          Text(f["name"], style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: unlocked ? const Color(0xFF1A2340) : Colors.grey)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
