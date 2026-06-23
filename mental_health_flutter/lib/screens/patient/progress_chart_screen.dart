import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';

class ProgressChartScreen extends StatefulWidget {
  const ProgressChartScreen({super.key});

  @override
  State<ProgressChartScreen> createState() => _ProgressChartScreenState();
}

class _ProgressChartScreenState extends State<ProgressChartScreen>
    with SingleTickerProviderStateMixin {
  static const _primary = Color(0xFFFF6B35);
  static const _green = Color(0xFF27AE60);
  static const _bg = Color(0xFFF7F8FC);
  static const _textDark = Color(0xFF1A2340);
  static const _textMid = Color(0xFF5A6B7A);

  late TabController _tabController;
  int _selectedPeriod = 1; // 0=Week, 1=Month, 2=Year
  bool _isLoading = true;
  String _healthScore = '0';

  // Dynamic mood data for the bar chart (7 days)
  final List<Map<String, dynamic>> _weeklyMoods = [];

  final List<Map<String, dynamic>> _stats = [
    {'label': 'Tasks Done', 'value': '0', 'icon': Icons.check_circle_outline_rounded, 'color': const Color(0xFF2980B9)},
    {'label': 'Streak', 'value': '0 days', 'icon': Icons.local_fire_department, 'color': const Color(0xFFFF6B35)},
    {'label': 'Mood Avg', 'value': 'N/A', 'icon': Icons.favorite_rounded, 'color': const Color(0xFFE91E8C)},
    {'label': 'Assessments', 'value': '0', 'icon': Icons.assignment_rounded, 'color': const Color(0xFF27AE60)},
  ];

  final List<Map<String, dynamic>> _milestones = [
    {'title': 'Complete First Wellness Check', 'date': 'Today', 'done': true},
    {'title': '7-Day Streak Achieved', 'date': 'Upcoming', 'done': false},
    {'title': 'Anxiety Level Reduced', 'date': 'Target: Next Month', 'done': false},
  ];

  final List<Map<String, dynamic>> _activityLog = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 0);
    _loadProgressData();
  }

  Future<void> _loadProgressData() async {
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final res = await http.get(
        Uri.parse('${AppConfig.apiUrl}${AppConfig.getWellnessSummaryEndpoint}'),
        headers: {'Authorization': 'Bearer ${auth.token}'},
      );
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        final data = body['data'] ?? {};
        
        final streak = data['streak'] ?? 0;
        
        // Parse weekly stats
        final List wStats = data['weeklyStats'] ?? [];
        _weeklyMoods.clear();
        
        double totalMoodScore = 0;
        int validMoods = 0;
        int totalDoneTasks = 0;

        for (var s in wStats.reversed) {
          final m = s['mood'];
          double score = 5.0; // default if null
          String emoji = '😌';
          
          if (m != null) {
            score = 10.0 - (m * 2.0); // 0->10, 1->8, 2->6, 3->4, 4->2
            switch(m) {
              case 0: emoji = '😄'; break;
              case 1: emoji = '😊'; break;
              case 2: emoji = '😌'; break;
              case 3: emoji = '😔'; break;
              case 4: emoji = '😰'; break;
            }
            totalMoodScore += score;
            validMoods++;
          }
          
          totalDoneTasks += (s['done'] as int? ?? 0);

          _weeklyMoods.add({
            'day': s['day'] ?? 'Day',
            'score': score,
            'mood': emoji,
          });
        }
        
        final avgMood = validMoods > 0 ? (totalMoodScore / validMoods).toStringAsFixed(1) : 'N/A';
        _healthScore = validMoods > 0 ? ((totalMoodScore / validMoods) * 10).toStringAsFixed(0) : '0';

        _stats[1]['value'] = '$streak days';
        _stats[2]['value'] = '$avgMood/10';
        _stats[0]['value'] = '$totalDoneTasks';
        
        _milestones[0]['done'] = totalDoneTasks > 0 || validMoods > 0;
        _milestones[1]['done'] = streak >= 7;
        
        if (data['todayLog'] != null) {
            _activityLog.add({
                'icon': Icons.favorite_rounded,
                'color': const Color(0xFFE91E8C),
                'detail': 'Wellness Check Completed',
                'date': 'Today',
                'type': 'Log'
            });
        }
      }
    } catch(e) {
      print('Error loading progress data: $e');
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('My Progress', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: _isLoading 
          ? const Center(child: Padding(
              padding: EdgeInsets.all(40.0),
              child: CircularProgressIndicator(),
            ))
          : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gradient header summary
            _buildHeaderSummary(),
            const SizedBox(height: 20),
            // Stats grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildStatsGrid(),
            ),
            const SizedBox(height: 24),
            // Mood chart
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildMoodChart(),
            ),
            const SizedBox(height: 24),
            // Milestones
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildMilestones(),
            ),
            const SizedBox(height: 24),
            // Activity log
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildActivityLog(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSummary() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Overall Wellness', style: GoogleFonts.inter(fontSize: 13, color: Colors.white70)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$_healthScore%', style: GoogleFonts.inter(fontSize: 52, fontWeight: FontWeight.bold, color: Colors.white, height: 1)),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          const Icon(Icons.trending_up, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text('+8% this month', style: GoogleFonts.inter(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('You\'re improving!', style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: double.tryParse(_healthScore) != null ? double.parse(_healthScore) / 100.0 : 0.0,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.2,
      ),
      itemCount: _stats.length,
      itemBuilder: (_, i) {
        final s = _stats[i];
        final color = s['color'] as Color;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(s['icon'] as IconData, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(s['value'] as String, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
                  Text(s['label'] as String, style: GoogleFonts.inter(fontSize: 10, color: _textMid), maxLines: 1),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMoodChart() {
    final periods = ['Week', 'Month', 'Year'];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Mood Tracker', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
              // Period selector
              Container(
                decoration: BoxDecoration(color: const Color(0xFFF5F6FA), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: List.generate(periods.length, (i) {
                    final sel = _selectedPeriod == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedPeriod = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: sel ? _primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(periods[i], style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: sel ? Colors.white : _textMid)),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Bar chart
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _weeklyMoods.map((d) {
                final score = d['score'] as double;
                final heightFraction = score / 10.0;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(d['mood'] as String, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      width: 28,
                      height: 90 * heightFraction,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_primary, _primary.withValues(alpha: 0.6)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(d['day'] as String, style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: _primary, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 6),
              Text('Mood score out of 10', style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMilestones() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Milestones', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: _milestones.asMap().entries.map((e) {
              final i = e.key;
              final m = e.value;
              final done = m['done'] as bool;
              return Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: done ? _green.withValues(alpha: 0.12) : const Color(0xFFF5F6FA),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                          color: done ? _green : const Color(0xFFCCCCCC),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m['title'] as String, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: done ? _textDark : _textMid)),
                            Text(m['date'] as String, style: GoogleFonts.inter(fontSize: 11, color: done ? _green : _primary)),
                          ],
                        ),
                      ),
                      if (done)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: _green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text('Done', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: _green)),
                        ),
                    ],
                  ),
                  if (i < _milestones.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(left: 15),
                      child: Container(
                        width: 2,
                        height: 18,
                        color: const Color(0xFFEEEEEE),
                      ),
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityLog() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recent Activity', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
        const SizedBox(height: 12),
        _activityLog.isEmpty
            ? Container(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text('No activity yet.', style: GoogleFonts.inter(color: _textMid)),
                ),
              )
            : Column(
                children: _activityLog.map((a) {
                  final color = a['color'] as Color;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                          child: Icon(a['icon'] as IconData, color: color, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a['detail'] as String, style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: _textDark)),
                              const SizedBox(height: 2),
                              Text(a['date'] as String, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text(a['type'] as String, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
      ],
    );
  }
}
