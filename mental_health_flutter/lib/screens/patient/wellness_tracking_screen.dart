import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';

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

  bool _isLoading = true;
  bool _isSaving = false;

  int _selectedMood = 2; // default: Calm
  Set<String> _selectedSymptoms = {};
  double _sleepHours = 6.5;
  double _energyLevel = 6.0;
  int _streak = 0;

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

  List<Map<String, dynamic>> _dailyTasks = [
    {'task': 'Drink 8 glasses of water', 'done': false, 'icon': Icons.local_drink, 'color': Color(0xFF2980B9)},
    {'task': '15 mins mindfulness', 'done': false, 'icon': Icons.self_improvement, 'color': Color(0xFF9B59B6)},
    {'task': 'Go for a walk', 'done': false, 'icon': Icons.directions_walk, 'color': Color(0xFF27AE60)},
  ];

  List<Map<String, dynamic>> _weeklyStats = [];

  @override
  void initState() {
    super.initState();
    _fetchWellnessData();
  }

  Future<void> _fetchWellnessData() async {
    try {
      final response = await ApiService().get('/wellness/summary');
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        if (!mounted) return;
        setState(() {
          _streak = data['streak'] ?? 0;
          
          if (data['todayLog'] != null) {
            final log = data['todayLog'];
            _selectedMood = log['mood'] ?? 2;
            _sleepHours = (log['sleepHours'] ?? 6.5).toDouble();
            _energyLevel = (log['energyLevel'] ?? 6.0).toDouble();
            
            if (log['symptoms'] != null) {
              _selectedSymptoms = Set<String>.from(log['symptoms']);
            }
            
            if (log['dailyTasks'] != null && (log['dailyTasks'] as List).isNotEmpty) {
              // Extract colors and icons correctly, parsing strings if necessary
              _dailyTasks = (log['dailyTasks'] as List).map((t) {
                // Determine icon
                IconData ic = Icons.check_circle_outline;
                if (t['icon'] == 'Icons.local_drink' || t['task'].contains('water')) ic = Icons.local_drink;
                if (t['icon'] == 'Icons.self_improvement' || t['task'].contains('mindfulness')) ic = Icons.self_improvement;
                if (t['icon'] == 'Icons.directions_walk' || t['task'].contains('walk')) ic = Icons.directions_walk;

                // Determine color
                Color c = _green;
                if (t['color'] != null && t['color'].toString().contains('2980B9')) c = Color(0xFF2980B9);
                if (t['color'] != null && t['color'].toString().contains('9B59B6')) c = Color(0xFF9B59B6);

                return {
                  'task': t['task'],
                  'done': t['done'],
                  'icon': ic,
                  'color': c,
                };
              }).toList();
            }
          }
          
          if (data['weeklyStats'] != null) {
            _weeklyStats = List<Map<String, dynamic>>.from(data['weeklyStats']);
          }
        });
      }
    } catch (e) {
      debugPrint("Error fetching wellness data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveWellnessLog() async {
    setState(() => _isSaving = true);
    try {
      // Serialize colors and icons
      final serializedTasks = _dailyTasks.map((t) {
        return {
          'task': t['task'],
          'done': t['done'],
          'icon': t['icon'].toString(),
          'color': t['color'].value.toRadixString(16).padLeft(8, '0'),
        };
      }).toList();

      final payload = {
        'mood': _selectedMood,
        'sleepHours': _sleepHours,
        'energyLevel': _energyLevel,
        'symptoms': _selectedSymptoms.toList(),
        'dailyTasks': serializedTasks,
      };

      final response = await ApiService().post('/wellness/log', data: payload);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (!mounted) return;
        setState(() {
          _streak = response.data['data'] != null ? response.data['data']['streak'] ?? _streak : _streak;
        });
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Wellness data saved successfully!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              backgroundColor: _green,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
      } else {
        throw Exception("Failed to save");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save wellness data. Please try again.', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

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
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: _primary))
        : SingleChildScrollView(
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
                Text('Wellness Tracking', style: GoogleFonts.inter(fontSize: 13, color: Colors.white70)),
                const SizedBox(height: 4),
                Text('Log your daily wellness', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _streak > 0 ? 0.5 : 0.0, // Just a visual indicator
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Track to build a streak!', style: GoogleFonts.inter(fontSize: 11, color: Colors.white70)),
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
                Text('$_streak', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, height: 1)),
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
    final doneCount = _dailyTasks.where((t) => t['done'] as bool).length;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionTitle(Icons.check_circle_outline_rounded, 'Daily Tasks', _green),
              Text('$doneCount/${_dailyTasks.length}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _green)),
            ],
          ),
          const SizedBox(height: 12),
          if (_dailyTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('No daily tasks set.', style: GoogleFonts.inter(color: _textMid)),
              ),
            )
          else
            ..._dailyTasks.asMap().entries.map((entry) {
              final i = entry.key;
              final t = entry.value;
              final isDone = t['done'] as bool;
              final color = t['color'] as Color;
              return Column(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _dailyTasks[i]['done'] = !isDone),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDone ? color.withValues(alpha: 0.12) : const Color(0xFFF5F6FA),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(t['icon'] as IconData, color: isDone ? color : const Color(0xFFCCCCCC), size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            t['task'] as String,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDone ? _textDark : _textMid,
                              decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                            ),
                          ),
                        ),
                        Icon(
                          isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                          color: isDone ? _green : const Color(0xFFCCCCCC),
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
          if (_weeklyStats.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('No weekly data available.', style: GoogleFonts.inter(color: _textMid)),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _weeklyStats.map((d) {
                final total = d['total'] as int;
                final fraction = total > 0 ? (d['done'] as int) / total : 0.0;
                final isToday = d['isToday'] == true;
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
        onPressed: _isSaving ? null : _saveWellnessLog,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _isSaving 
          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : Text('Save Today\'s Log', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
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
