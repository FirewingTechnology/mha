import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WellnessTrackingScreen extends StatefulWidget {
  const WellnessTrackingScreen({super.key});

  @override
  State<WellnessTrackingScreen> createState() => _WellnessTrackingScreenState();
}

class _WellnessTrackingScreenState extends State<WellnessTrackingScreen> {
  static const _primary = Color(0xFFFF6B35);
  static const _green = Color(0xFF27AE60);
  static const _purple = Color(0xFF9B59B6);
  static const _blue = Color(0xFF2980B9);
  static const _bg = Color(0xFFF7F8FC);
  static const _textDark = Color(0xFF1A2340);
  static const _textMid = Color(0xFF5A6B7A);

  int _selectedMood = 2; // default: Calm
  final Set<String> _selectedSymptoms = {'Stress', 'Anxiety'};
  double _sleepHours = 6.5;
  double _energyLevel = 6.0;

  final List<Map<String, dynamic>> _moods = [
    {'emoji': '😄', 'label': 'Great', 'color': Color(0xFF27AE60)},
    {'emoji': '😊', 'label': 'Good', 'color': Color(0xFF2980B9)},
    {'emoji': '😌', 'label': 'Calm', 'color': Color(0xFF9B59B6)},
    {'emoji': '😔', 'label': 'Low', 'color': Color(0xFFFF6B35)},
    {'emoji': '😰', 'label': 'Anxious', 'color': Color(0xFFE74C3C)},
  ];

  final List<String> _symptoms = [
    'Anxiety', 'Depression', 'Stress', 'Irritability',
    'Sleep Issues', 'Low Energy', 'Racing Thoughts', 'Loneliness',
  ];

  final List<Map<String, dynamic>> _dailyTasks = [
    {'task': '10-min Mindfulness Meditation', 'done': true, 'icon': Icons.self_improvement, 'color': Color(0xFF9B59B6)},
    {'task': 'Breathing Exercises (5 min)', 'done': true, 'icon': Icons.air, 'color': Color(0xFF2980B9)},
    {'task': 'Evening Walk (30 min)', 'done': false, 'icon': Icons.directions_walk_rounded, 'color': Color(0xFF27AE60)},
    {'task': 'Journal Writing', 'done': false, 'icon': Icons.edit_note_rounded, 'color': Color(0xFFFF6B35)},
    {'task': 'Drink 8 Glasses of Water', 'done': true, 'icon': Icons.water_drop_rounded, 'color': Color(0xFF2980B9)},
  ];

  final List<Map<String, dynamic>> _weeklyStats = [
    {'day': 'M', 'done': 4, 'total': 5},
    {'day': 'T', 'done': 3, 'total': 5},
    {'day': 'W', 'done': 5, 'total': 5},
    {'day': 'T', 'done': 2, 'total': 5},
    {'day': 'F', 'done': 4, 'total': 5},
    {'day': 'S', 'done': 5, 'total': 5},
    {'day': 'S', 'done': 3, 'total': 5},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Wellness Tracking', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_today_outlined, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWellnessSummaryHeader(),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildMoodLogger(),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildSleepEnergy(),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildSymptomsTracker(),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildDailyTasks(),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildWeeklyActivity(),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildSaveButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWellnessSummaryHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's Wellness", style: GoogleFonts.inter(fontSize: 13, color: Colors.white70)),
                const SizedBox(height: 4),
                Text('3 of 5 tasks done', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: 0.6,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 6),
                Text('60% complete — keep going!', style: GoogleFonts.inter(fontSize: 11, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('7', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, height: 1)),
                Text('streak', style: GoogleFonts.inter(fontSize: 10, color: Colors.white70)),
                const Icon(Icons.local_fire_department, color: Colors.white, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodLogger() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.favorite_rounded, 'How are you feeling?', _primary),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_moods.length, (i) {
              final m = _moods[i];
              final selected = _selectedMood == i;
              final color = m['color'] as Color;
              return GestureDetector(
                onTap: () => setState(() => _selectedMood = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selected ? color.withValues(alpha: 0.12) : const Color(0xFFF5F6FA),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: selected ? color : Colors.transparent, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(m['emoji'] as String, style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 4),
                      Text(m['label'] as String, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.w600, color: selected ? color : _textMid)),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepEnergy() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.bedtime_rounded, 'Sleep & Energy', _blue),
          const SizedBox(height: 20),
          // Sleep slider
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: _blue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.bedtime_rounded, color: _blue, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Sleep Duration', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _textDark)),
                        Text('${_sleepHours.toStringAsFixed(1)}h', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _blue)),
                      ],
                    ),
                    SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: _blue,
                        inactiveTrackColor: _blue.withValues(alpha: 0.2),
                        thumbColor: _blue,
                        overlayColor: _blue.withValues(alpha: 0.1),
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                      ),
                      child: Slider(
                        value: _sleepHours,
                        min: 0,
                        max: 12,
                        divisions: 24,
                        onChanged: (v) => setState(() => _sleepHours = v),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('0h', style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
                        Text('12h', style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 20),
          // Energy slider
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: _green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.bolt_rounded, color: _green, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Energy Level', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _textDark)),
                        Text('${_energyLevel.toStringAsFixed(0)}/10', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _green)),
                      ],
                    ),
                    SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: _green,
                        inactiveTrackColor: _green.withValues(alpha: 0.2),
                        thumbColor: _green,
                        overlayColor: _green.withValues(alpha: 0.1),
                        trackHeight: 4,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                      ),
                      child: Slider(
                        value: _energyLevel,
                        min: 0,
                        max: 10,
                        divisions: 10,
                        onChanged: (v) => setState(() => _energyLevel = v),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Low', style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
                        Text('High', style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSymptomsTracker() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.monitor_heart_rounded, 'Symptoms Today', _purple),
          const SizedBox(height: 4),
          Text('Tap all that apply', style: GoogleFonts.inter(fontSize: 12, color: _textMid)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _symptoms.map((s) {
              final sel = _selectedSymptoms.contains(s);
              return GestureDetector(
                onTap: () => setState(() => sel ? _selectedSymptoms.remove(s) : _selectedSymptoms.add(s)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel ? _purple : const Color(0xFFF5F6FA),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: sel ? _purple : const Color(0xFFDDE2ED)),
                  ),
                  child: Text(s, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: sel ? Colors.white : _textMid)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyTasks() {
    final done = _dailyTasks.where((t) => t['done'] as bool).length;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionTitle(Icons.check_circle_outline_rounded, 'Daily Tasks', _green),
              Text('$done/${_dailyTasks.length}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _green)),
            ],
          ),
          const SizedBox(height: 12),
          ..._dailyTasks.asMap().entries.map((entry) {
            final i = entry.key;
            final t = entry.value;
            final done = t['done'] as bool;
            final color = t['color'] as Color;
            return Column(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _dailyTasks[i]['done'] = !done),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: done ? color.withValues(alpha: 0.12) : const Color(0xFFF5F6FA),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(t['icon'] as IconData, color: done ? color : const Color(0xFFCCCCCC), size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          t['task'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: done ? _textDark : _textMid,
                            decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
                          ),
                        ),
                      ),
                      Icon(
                        done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                        color: done ? _green : const Color(0xFFCCCCCC),
                        size: 22,
                      ),
                    ],
                  ),
                ),
                if (i < _dailyTasks.length - 1) const Divider(height: 20),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildWeeklyActivity() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(Icons.bar_chart_rounded, 'This Week\'s Activity', _primary),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: _weeklyStats.map((d) {
              final fraction = (d['done'] as int) / (d['total'] as int);
              final isToday = d == _weeklyStats[4]; // Friday = today dummy
              return Column(
                children: [
                  Container(
                    width: 32,
                    height: 80 * fraction,
                    decoration: BoxDecoration(
                      color: isToday ? _primary : _primary.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(d['day'] as String, style: GoogleFonts.inter(fontSize: 11, color: isToday ? _primary : _textMid, fontWeight: isToday ? FontWeight.bold : FontWeight.normal)),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Wellness data saved!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              backgroundColor: _green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: Text('Save Today\'s Log', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(IconData icon, String title, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
      ],
    );
  }
}
