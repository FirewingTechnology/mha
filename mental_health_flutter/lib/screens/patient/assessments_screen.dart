import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─── Theme ───────────────────────────────────────────────────────────────────
const _orange = Color(0xFFFF6B35);
const _green = Color(0xFF27AE60);
const _bg = Color(0xFFF7F8FC);
const _textDark = Color(0xFF1A2340);
const _textMid = Color(0xFF5A6B7A);
const _purple = Color(0xFF9B59B6);
const _blue = Color(0xFF2980B9);
const _amber = Color(0xFFE67E22);

// ─── Data Models ─────────────────────────────────────────────────────────────

class _Question {
  final String text;
  final List<String> options;
  const _Question({required this.text, required this.options});
}

class _Assessment {
  final String id, title, description, category, duration, emoji;
  final Color color;
  final int maxScore;
  final List<_Question> questions;
  final List<String> severityLabels;
  final List<int> severityBounds;
  final String tip;

  const _Assessment({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.duration,
    required this.emoji,
    required this.color,
    required this.maxScore,
    required this.questions,
    required this.severityLabels,
    required this.severityBounds,
    required this.tip,
  });
}

class _CompletedRecord {
  final String assessmentId, title, emoji, severity, date;
  final int score, maxScore;
  final Color color;
  const _CompletedRecord({
    required this.assessmentId,
    required this.title,
    required this.emoji,
    required this.severity,
    required this.date,
    required this.score,
    required this.maxScore,
    required this.color,
  });
}

// ─── Quiz Data ────────────────────────────────────────────────────────────────

final List<_Assessment> _assessments = [
  _Assessment(
    id: 'PHQ9',
    title: 'PHQ-9 Depression Scale',
    description: 'Screens for depression severity using 9 validated questions about how you\'ve been feeling over the last 2 weeks.',
    category: 'Depression',
    duration: '5 min',
    emoji: '😞',
    color: _orange,
    maxScore: 27,
    severityLabels: ['Minimal', 'Mild', 'Moderate', 'Moderately Severe', 'Severe'],
    severityBounds: [4, 9, 14, 19],
    tip: 'Answer based on how often you\'ve experienced each over the last 2 weeks.',
    questions: const [
      _Question(text: 'Little interest or pleasure in doing things?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Feeling down, depressed, or hopeless?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Trouble falling or staying asleep, or sleeping too much?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Feeling tired or having little energy?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Poor appetite or overeating?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Feeling bad about yourself — or that you are a failure?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Trouble concentrating on things like reading or watching TV?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Moving or speaking so slowly that others could have noticed? Or being fidgety?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Thoughts that you would be better off dead or of hurting yourself?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
    ],
  ),
  _Assessment(
    id: 'GAD7',
    title: 'GAD-7 Anxiety Scale',
    description: 'Measures generalised anxiety disorder levels with 7 clinically validated questions about worry and nervousness.',
    category: 'Anxiety',
    duration: '4 min',
    emoji: '😰',
    color: _purple,
    maxScore: 21,
    severityLabels: ['Minimal', 'Mild', 'Moderate', 'Severe'],
    severityBounds: [4, 9, 14],
    tip: 'Think about how often you\'ve been bothered by each problem over the last 2 weeks.',
    questions: const [
      _Question(text: 'Feeling nervous, anxious, or on edge?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Not being able to stop or control worrying?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Worrying too much about different things?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Trouble relaxing?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Being so restless that it\'s hard to sit still?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Becoming easily annoyed or irritable?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
      _Question(text: 'Feeling afraid as if something awful might happen?', options: ['Not at all', 'Several days', 'More than half the days', 'Nearly every day']),
    ],
  ),
  _Assessment(
    id: 'DASS21',
    title: 'DASS-21 Stress Scale',
    description: 'Evaluates Depression, Anxiety and Stress across 21 questions to give a holistic picture of your mental state.',
    category: 'Stress',
    duration: '8 min',
    emoji: '😤',
    color: _amber,
    maxScore: 42,
    severityLabels: ['Normal', 'Mild', 'Moderate', 'Severe'],
    severityBounds: [9, 18, 27],
    tip: 'Rate how much each statement applied to you over the past week.',
    questions: const [
      _Question(text: 'I found it hard to wind down.', options: ['Did not apply', 'Applied somewhat', 'Applied considerably', 'Applied very much']),
      _Question(text: 'I was aware of dryness of my mouth.', options: ['Did not apply', 'Applied somewhat', 'Applied considerably', 'Applied very much']),
      _Question(text: 'I couldn\'t seem to experience any positive feeling at all.', options: ['Did not apply', 'Applied somewhat', 'Applied considerably', 'Applied very much']),
      _Question(text: 'I experienced breathing difficulty.', options: ['Did not apply', 'Applied somewhat', 'Applied considerably', 'Applied very much']),
      _Question(text: 'I found it difficult to work up the initiative to do things.', options: ['Did not apply', 'Applied somewhat', 'Applied considerably', 'Applied very much']),
      _Question(text: 'I tended to over-react to situations.', options: ['Did not apply', 'Applied somewhat', 'Applied considerably', 'Applied very much']),
      _Question(text: 'I experienced trembling (e.g., in the hands).', options: ['Did not apply', 'Applied somewhat', 'Applied considerably', 'Applied very much']),
    ],
  ),
  _Assessment(
    id: 'WHO5',
    title: 'WHO-5 Wellbeing Index',
    description: 'A quick 5-question validated tool to measure your overall psychological wellbeing and quality of life.',
    category: 'Wellbeing',
    duration: '2 min',
    emoji: '🌟',
    color: _green,
    maxScore: 25,
    severityLabels: ['Poor', 'Low', 'Moderate', 'Good'],
    severityBounds: [7, 12, 18],
    tip: 'Over the last 2 weeks, how often have you felt each of the following?',
    questions: const [
      _Question(text: 'I have felt cheerful and in good spirits.', options: ['At no time', 'Some of the time', 'More than half the time', 'All of the time']),
      _Question(text: 'I have felt calm and relaxed.', options: ['At no time', 'Some of the time', 'More than half the time', 'All of the time']),
      _Question(text: 'I have felt active and vigorous.', options: ['At no time', 'Some of the time', 'More than half the time', 'All of the time']),
      _Question(text: 'I woke up feeling fresh and rested.', options: ['At no time', 'Some of the time', 'More than half the time', 'All of the time']),
      _Question(text: 'My daily life has been filled with things that interest me.', options: ['At no time', 'Some of the time', 'More than half the time', 'All of the time']),
    ],
  ),
  _Assessment(
    id: 'PSQI',
    title: 'Sleep Quality (PSQI)',
    description: 'Evaluates your sleep habits and quality across key dimensions including duration, disturbances, and daytime function.',
    category: 'Sleep',
    duration: '6 min',
    emoji: '😴',
    color: _blue,
    maxScore: 21,
    severityLabels: ['Good Sleep', 'Mild Issues', 'Moderate Issues', 'Severe Issues'],
    severityBounds: [5, 10, 15],
    tip: 'Think about your typical sleep pattern over the last month.',
    questions: const [
      _Question(text: 'How long does it take you to fall asleep at night?', options: ['< 15 min', '16–30 min', '31–60 min', '> 60 min']),
      _Question(text: 'How often do you wake up during the night?', options: ['Never', 'Less than once a week', 'Once or twice a week', '3+ times a week']),
      _Question(text: 'How often do you feel your sleep is insufficient?', options: ['Never', 'Less than once a week', 'Once or twice a week', '3+ times a week']),
      _Question(text: 'How often do you experience disturbing dreams?', options: ['Never', 'Less than once a week', 'Once or twice a week', '3+ times a week']),
      _Question(text: 'How often do you feel too hot or too cold while sleeping?', options: ['Never', 'Less than once a week', 'Once or twice a week', '3+ times a week']),
      _Question(text: 'How often do you have trouble staying awake during daytime?', options: ['Never', 'Less than once a week', 'Once or twice a week', '3+ times a week']),
      _Question(text: 'How much of a problem has it been to keep up enthusiasm for daily tasks?', options: ['Not a problem', 'Only a slight problem', 'Somewhat of a problem', 'A very big problem']),
    ],
  ),
];

final List<_CompletedRecord> _history = [
  _CompletedRecord(assessmentId: 'PHQ9', title: 'PHQ-9 Depression Scale', emoji: '😞', severity: 'Mild', date: 'Feb 20, 2026', score: 12, maxScore: 27, color: _orange),
  _CompletedRecord(assessmentId: 'GAD7', title: 'GAD-7 Anxiety Scale', emoji: '😰', severity: 'Minimal', date: 'Feb 13, 2026', score: 4, maxScore: 21, color: _purple),
  _CompletedRecord(assessmentId: 'PSQI', title: 'Sleep Quality (PSQI)', emoji: '😴', severity: 'Moderate Issues', date: 'Feb 6, 2026', score: 11, maxScore: 21, color: _blue),
];

// ─── Main Screen ─────────────────────────────────────────────────────────────

class AssessmentsScreen extends StatefulWidget {
  const AssessmentsScreen({super.key});
  @override
  State<AssessmentsScreen> createState() => _AssessmentsScreenState();
}

class _AssessmentsScreenState extends State<AssessmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  String _filter = 'All';
  final _filters = ['All', 'Depression', 'Anxiety', 'Stress', 'Wellbeing', 'Sleep'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  List<_Assessment> get _filtered {
    if (_filter == 'All') return _assessments;
    return _assessments.where((a) => a.category == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, inner) => [
          SliverAppBar(
            automaticallyImplyLeading: false,
            pinned: true,
            expandedHeight: MediaQuery.of(context).padding.top + 210,
            backgroundColor: _orange,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _header(context),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(88),
              child: Container(
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TabBar(
                      controller: _tab,
                      indicatorColor: _orange,
                      labelColor: _orange,
                      unselectedLabelColor: _textMid,
                      labelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
                      unselectedLabelStyle: GoogleFonts.inter(fontSize: 13),
                      tabs: const [Tab(text: 'Available'), Tab(text: 'History')],
                    ),
                    if (_tab.index == 0)
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          itemCount: _filters.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final f = _filters[i];
                            final active = _filter == f;
                            return GestureDetector(
                              onTap: () => setState(() => _filter = f),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                                decoration: BoxDecoration(
                                  color: active ? _orange : _orange.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(f, style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w600, color: active ? Colors.white : _orange)),
                              ),
                            );
                          },
                        ),
                      )
                    else
                      const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tab,
          children: [_availableTab(), _historyTab()],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, left: 20, right: 20, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('Assessments', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text('Track your mental wellness with validated tests', style: GoogleFonts.inter(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.85))),
          const SizedBox(height: 16),
          Row(
            children: [
              _statPill('3 Done', Icons.check_circle_outline),
              const SizedBox(width: 10),
              _statPill('34% Better', Icons.trending_up_rounded),
              const SizedBox(width: 10),
              _statPill('5 Tests', Icons.assignment_outlined),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text('Anxiety score improved 34% since last month 🎉', style: GoogleFonts.inter(fontSize: 11.5, color: Colors.white, fontWeight: FontWeight.w500))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statPill(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: Colors.white),
        const SizedBox(width: 5),
        Text(label, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
      ]),
    );
  }

  // ─── Available Tab ─────────────────────────────────────────────────────────
  Widget _availableTab() {
    final list = _filtered;
    return list.isEmpty
        ? Center(child: Text('No tests in this category.', style: GoogleFonts.inter(color: _textMid)))
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: list.length,
            itemBuilder: (_, i) => _assessmentCard(list[i]),
          );
  }

  Widget _assessmentCard(_Assessment a) {
    return GestureDetector(
      onTap: () => _startAssessment(a),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: a.color.withValues(alpha: 0.08),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(color: a.color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(16)),
                    child: Center(child: Text(a.emoji, style: const TextStyle(fontSize: 26))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
                      const SizedBox(height: 4),
                      Text(a.description, style: GoogleFonts.inter(fontSize: 11, color: _textMid, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  _badge(a.category, a.color),
                  const SizedBox(width: 8),
                  Icon(Icons.timer_outlined, size: 13, color: _textMid),
                  const SizedBox(width: 4),
                  Text(a.duration, style: GoogleFonts.inter(fontSize: 11.5, color: _textMid)),
                  const SizedBox(width: 8),
                  Icon(Icons.quiz_outlined, size: 13, color: _textMid),
                  const SizedBox(width: 4),
                  Text('${a.questions.length}Q', style: GoogleFonts.inter(fontSize: 11.5, color: _textMid)),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () => _startAssessment(a),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: a.color,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text('Start', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }

  // ─── History Tab ───────────────────────────────────────────────────────────
  Widget _historyTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      children: [
        _trendCard(),
        const SizedBox(height: 16),
        Text('Past Results', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
        const SizedBox(height: 12),
        ..._history.map(_historyCard),
      ],
    );
  }

  Widget _trendCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF27AE60), Color(0xFF2ECC71)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.trending_up_rounded, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text('Trend Overview', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
          ]),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _trendPill('PHQ-9', 12, 27, Colors.white),
            _trendPill('GAD-7', 4, 21, Colors.white),
            _trendPill('PSQI', 11, 21, Colors.white),
          ]),
        ],
      ),
    );
  }

  Widget _trendPill(String name, int score, int max, Color color) {
    final pct = score / max;
    return Column(children: [
      Text(name, style: GoogleFonts.inter(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      SizedBox(
        width: 80,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: pct, minHeight: 7, backgroundColor: Colors.white30, valueColor: const AlwaysStoppedAnimation(Colors.white)),
        ),
      ),
      const SizedBox(height: 4),
      Text('$score/$max', style: GoogleFonts.inter(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _historyCard(_CompletedRecord r) {
    final sevColors = {'Minimal': _green, 'Mild': _amber, 'Moderate': _orange, 'Moderately Severe': Colors.deepOrange, 'Severe': Colors.red, 'Normal': _green, 'Good Sleep': _green, 'Mild Issues': _amber, 'Moderate Issues': _orange, 'Severe Issues': Colors.red, 'Good': _green, 'Low': _amber, 'Poor': Colors.red};
    final sc = sevColors[r.severity] ?? _orange;
    final pct = r.score / r.maxScore;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(r.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(child: Text(r.title, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: sc.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
            child: Text(r.severity, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: sc)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Score: ${r.score}/${r.maxScore}', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: _textDark)),
          Text(r.date, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: pct, minHeight: 8, backgroundColor: const Color(0xFFEEEEEE), valueColor: AlwaysStoppedAnimation(sc)),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showReportSheet(context, r),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFDDE2ED)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 9)),
              child: Text('View Report', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: _textDark)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                final a = _assessments.firstWhere((e) => e.id == r.assessmentId, orElse: () => _assessments.first);
                _startAssessment(a);
              },
              style: ElevatedButton.styleFrom(backgroundColor: _orange, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 9)),
              child: Text('Retake', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ]),
      ]),
    );
  }

  void _startAssessment(_Assessment a) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => _QuizScreen(assessment: a)));
  }

  void _showReportSheet(BuildContext ctx, _CompletedRecord r) {
    showModalBottomSheet(
      context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _ReportSheet(record: r),
    );
  }
}

// ─── Quiz Screen ─────────────────────────────────────────────────────────────

class _QuizScreen extends StatefulWidget {
  final _Assessment assessment;
  const _QuizScreen({super.key, required this.assessment});
  @override
  State<_QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<_QuizScreen> with SingleTickerProviderStateMixin {
  int _current = 0;
  int? _selected;
  final Map<int, int> _answers = {};
  late AnimationController _anim;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeIn);
    _anim.forward();
  }

  @override
  void dispose() { _anim.dispose(); super.dispose(); }

  void _goNext() {
    if (_selected == null) return;
    _answers[_current] = _selected!;
    if (_current < widget.assessment.questions.length - 1) {
      _anim.reverse().then((_) {
        setState(() { _current++; _selected = _answers[_current]; _anim.forward(); });
      });
    } else {
      final total = _answers.values.fold(0, (s, v) => s + v);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => _ResultScreen(assessment: widget.assessment, score: total)),
      );
    }
  }

  void _goBack() {
    if (_current == 0) { _confirmExit(); return; }
    _answers[_current] = _selected ?? 0;
    _anim.reverse().then((_) {
      setState(() { _current--; _selected = _answers[_current]; _anim.forward(); });
    });
  }

  void _confirmExit() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Exit Test?', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: Text('Your progress will be lost. Are you sure you want to exit?', style: GoogleFonts.inter(color: _textMid, height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Stay', style: GoogleFonts.inter(color: _textMid))),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            style: ElevatedButton.styleFrom(backgroundColor: _orange, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text('Exit', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.assessment;
    final q = a.questions[_current];
    final total = a.questions.length;
    final progress = (_current + 1) / total;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: a.color,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: _goBack,
          child: Container(margin: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.arrow_back_rounded, size: 20, color: Colors.white)),
        ),
        title: Text(a.title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white), overflow: TextOverflow.ellipsis),
        actions: [
          TextButton(onPressed: _confirmExit, child: Text('Exit', style: GoogleFonts.inter(color: Colors.white70, fontSize: 13))),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: progress, backgroundColor: Colors.white30, valueColor: const AlwaysStoppedAnimation(Colors.white), minHeight: 4),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('Question ${_current + 1} of $total', style: GoogleFonts.inter(fontSize: 12, color: _textMid, fontWeight: FontWeight.w500)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: a.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                child: Text(a.category, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: a.color)),
              ),
            ]),
            const SizedBox(height: 16),
            FadeTransition(
              opacity: _fade,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))]),
                    child: Text(q.text, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: _textDark, height: 1.5)),
                  ),
                  if (_current == 0) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: a.color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
                      child: Row(children: [
                        Icon(Icons.lightbulb_outline_rounded, color: a.color, size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(a.tip, style: GoogleFonts.inter(fontSize: 11.5, color: a.color, height: 1.4))),
                      ]),
                    ),
                  ],
                  const SizedBox(height: 20),
                  ...List.generate(q.options.length, (i) {
                    final chosen = _selected == i;
                    return GestureDetector(
                      onTap: () => setState(() => _selected = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: chosen ? a.color.withValues(alpha: 0.08) : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: chosen ? a.color : const Color(0xFFDDE2ED), width: chosen ? 2 : 1),
                          boxShadow: chosen ? [] : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
                        ),
                        child: Row(children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 22, height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: chosen ? a.color : Colors.transparent,
                              border: Border.all(color: chosen ? a.color : const Color(0xFFCCCCCC), width: 2),
                            ),
                            child: chosen ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(q.options[i], style: GoogleFonts.inter(fontSize: 13.5, fontWeight: chosen ? FontWeight.w600 : FontWeight.normal, color: chosen ? a.color : _textDark))),
                        ]),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selected != null ? _goNext : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: a.color,
                  disabledBackgroundColor: const Color(0xFFE0E0E0),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text(
                  _current == total - 1 ? 'Submit' : 'Next →',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _selected != null ? Colors.white : Colors.grey),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Result Screen ────────────────────────────────────────────────────────────

class _ResultScreen extends StatelessWidget {
  final _Assessment assessment;
  final int score;
  const _ResultScreen({super.key, required this.assessment, required this.score});

  String _severity() {
    final bounds = assessment.severityBounds;
    final labels = assessment.severityLabels;
    for (int i = 0; i < bounds.length; i++) {
      if (score < bounds[i]) return labels[i];
    }
    return labels.last;
  }

  Color _severityColor() {
    final sevIdx = assessment.severityLabels.indexOf(_severity());
    final colors = [_green, _amber, _orange, Colors.deepOrange, Colors.red];
    return colors[sevIdx.clamp(0, colors.length - 1)];
  }

  String _interpretation() {
    final sev = _severity();
    const interp = {
      'Minimal': 'Great news! Your symptoms are minimal. Keep up healthy habits and continue monitoring your wellbeing.',
      'Normal': 'Your levels are within the normal range. Keep practising self-care and stress management.',
      'Good Sleep': 'Your sleep quality looks healthy! Maintain your sleep schedule and bedtime routine.',
      'Good': 'Your wellbeing score is positive. Keep engaging in activities that bring you joy.',
      'Mild': 'You are experiencing mild symptoms. Consider self-care strategies such as exercise, mindfulness, and connecting with others.',
      'Mild Issues': 'You have some mild sleep concerns. Try establishing a consistent bedtime routine.',
      'Low': 'Your wellbeing is somewhat low. Try adding small joyful activities to your daily routine.',
      'Moderate': 'Moderate symptoms detected. Consulting a mental health professional for guidance is recommended.',
      'Moderate Issues': 'Your sleep is moderately affected. Consider speaking with a sleep specialist or counsellor.',
      'Moderately Severe': 'Your symptoms are moderately severe. Please reach out to a mental health professional soon.',
      'Severe': 'Significant symptoms detected. We strongly encourage you to seek professional support as soon as possible.',
      'Severe Issues': 'Significant sleep disruption detected. Professional evaluation is highly recommended.',
      'Poor': 'Your wellbeing score is low. Speaking with a mental health professional can help you develop coping strategies.',
    };
    return interp[sev] ?? 'Based on your responses, speaking with a mental health professional may be beneficial.';
  }

  @override
  Widget build(BuildContext context) {
    final a = assessment;
    final pct = score / a.maxScore;
    final sev = _severity();
    final sevColor = _severityColor();

    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: a.color,
            leading: IconButton(
              icon: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.close_rounded, size: 18, color: Colors.white)),
              onPressed: () { Navigator.pop(context); Navigator.pop(context); },
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Container(
                decoration: BoxDecoration(gradient: LinearGradient(colors: [a.color, a.color.withValues(alpha: 0.8)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    Text('Assessment Complete!', style: GoogleFonts.inter(fontSize: 13, color: Colors.white70)),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: 120, height: 120,
                      child: Stack(alignment: Alignment.center, children: [
                        CircularProgressIndicator(value: pct, strokeWidth: 9, backgroundColor: Colors.white30, valueColor: const AlwaysStoppedAnimation(Colors.white)),
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          Text('$score', style: GoogleFonts.inter(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('/ ${a.maxScore}', style: GoogleFonts.inter(fontSize: 13, color: Colors.white70)),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    Text(a.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(color: sevColor, borderRadius: BorderRadius.circular(20)),
                      child: Text(sev, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Interpretation card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: sevColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.info_outline_rounded, color: sevColor, size: 22)),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('What this means', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
                      const SizedBox(height: 6),
                      Text(_interpretation(), style: GoogleFonts.inter(fontSize: 12.5, color: _textMid, height: 1.5)),
                    ])),
                  ]),
                ),
                const SizedBox(height: 20),
                // Severity scale
                Text('Severity Scale', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))]),
                  child: Column(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(value: pct, minHeight: 12, backgroundColor: const Color(0xFFEEEEEE), valueColor: AlwaysStoppedAnimation(sevColor)),
                    ),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: a.severityLabels.map((l) {
                      final active = l == sev;
                      return Column(children: [
                        Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: active ? sevColor : const Color(0xFFCCCCCC))),
                        const SizedBox(height: 4),
                        Text(l, style: GoogleFonts.inter(fontSize: 8.5, fontWeight: active ? FontWeight.bold : FontWeight.normal, color: active ? sevColor : _textMid)),
                      ]);
                    }).toList()),
                  ]),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: _orange, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
                    child: Text('Book a Session', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () { Navigator.pop(context); Navigator.pop(context); },
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFDDE2ED)), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                    child: Text('Back to Assessments', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: _textDark)),
                  ),
                ),
                const SizedBox(height: 30),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Report Bottom Sheet ──────────────────────────────────────────────────────

class _ReportSheet extends StatelessWidget {
  final _CompletedRecord record;
  const _ReportSheet({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final pct = record.score / record.maxScore;
    final sevColors = {'Minimal': _green, 'Mild': _amber, 'Moderate': _orange, 'Moderately Severe': Colors.deepOrange, 'Severe': Colors.red, 'Normal': _green, 'Good Sleep': _green, 'Mild Issues': _amber, 'Moderate Issues': _orange, 'Severe Issues': Colors.red, 'Good': _green, 'Low': _amber, 'Poor': Colors.red};
    final sc = sevColors[record.severity] ?? _orange;
    const recs = [
      ('🧘', 'Try 10 minutes of mindful breathing each morning to reduce cortisol levels.'),
      ('🏃', 'Regular aerobic exercise (30 min/day) has been shown to reduce anxiety and depression symptoms.'),
      ('📵', 'Limit screen time 1 hour before bed for better sleep and mood regulation.'),
      ('🤝', 'Social connection is powerful — schedule one meaningful conversation this week.'),
    ];
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      minChildSize: 0.4,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(20),
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFDDE2ED), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Row(children: [
              Text(record.emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(child: Text(record.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark))),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: Colors.grey)),
            ]),
            const SizedBox(height: 4),
            Text(record.date, style: GoogleFonts.inter(fontSize: 12, color: _textMid)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: Text('Score: ${record.score}/${record.maxScore}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _textDark))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: sc.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Text(record.severity, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: sc)),
              ),
            ]),
            const SizedBox(height: 10),
            ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: pct, minHeight: 10, backgroundColor: const Color(0xFFEEEEEE), valueColor: AlwaysStoppedAnimation(sc))),
            const SizedBox(height: 24),
            Text('Recommendations', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
            const SizedBox(height: 12),
            ...recs.map((r) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(14)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.$1, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 12),
                Expanded(child: Text(r.$2, style: GoogleFonts.inter(fontSize: 12.5, color: _textMid, height: 1.4))),
              ]),
            )),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: _orange, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
                child: Text('Book a Session', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
