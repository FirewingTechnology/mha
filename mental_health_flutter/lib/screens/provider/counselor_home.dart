import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/portal_selection_screen.dart';

const _orange = Color(0xFFFF6B35);
const _green = Color(0xFF27AE60);
const _bg = Color(0xFFF7F8FC);
const _textDark = Color(0xFF1A2340);
const _textMid = Color(0xFF5A6B7A);
const _purple = Color(0xFF9B59B6);
const _blue = Color(0xFF2980B9);
const _amber = Color(0xFFE67E22);

class _Session {
  final String clientName, time, focus, status, initials;
  final Color avatarColor;
  final int sessionNo;
  const _Session({required this.clientName, required this.time, required this.focus, required this.status, required this.initials, required this.avatarColor, required this.sessionNo});
}

class _Client {
  final String name, goal, progress, initials;
  final Color avatarColor, progressColor;
  final double pct;
  const _Client({required this.name, required this.goal, required this.progress, required this.initials, required this.avatarColor, required this.progressColor, required this.pct});
}

final _todaySessions = [
  const _Session(clientName: 'Ananya Rao', time: '9:30 AM', focus: 'Stress Management', status: 'Confirmed', initials: 'AR', avatarColor: _orange, sessionNo: 6),
  const _Session(clientName: 'Rohan Desai', time: '11:00 AM', focus: 'Relationship Issues', status: 'Confirmed', initials: 'RD', avatarColor: _purple, sessionNo: 3),
  const _Session(clientName: 'Kavya Nair', time: '1:30 PM', focus: 'Career Anxiety', status: 'Pending', initials: 'KN', avatarColor: _blue, sessionNo: 9),
];

final _clients = [
  const _Client(name: 'Ananya Rao', goal: 'Managing work stress', progress: '6/10 sessions', initials: 'AR', avatarColor: _orange, progressColor: _orange, pct: 0.60),
  const _Client(name: 'Rohan Desai', goal: 'Rebuilding relationships', progress: '3/8 sessions', initials: 'RD', avatarColor: _purple, progressColor: _purple, pct: 0.37),
  const _Client(name: 'Meena Pillai', goal: 'Social anxiety relief', progress: '7/10 sessions', initials: 'MP', avatarColor: _green, progressColor: _green, pct: 0.70),
];

class CounselorHome extends StatelessWidget {
  final void Function(int) onTabSwitch;
  const CounselorHome({super.key, required this.onTabSwitch});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _buildHeader(context),
          SliverToBoxAdapter(child: _buildStats()),
          SliverToBoxAdapter(child: _buildMoodInsight()),
          SliverToBoxAdapter(child: _buildTherapyToolkit()),
          SliverToBoxAdapter(child: _buildQuickActions()),
          SliverToBoxAdapter(child: _sectionHeader("Today's Sessions", '${_todaySessions.length} scheduled', onTap: () => onTabSwitch(2))),
          SliverList(delegate: SliverChildBuilderDelegate((_, i) => _sessionCard(_todaySessions[i]), childCount: _todaySessions.length)),
          SliverToBoxAdapter(child: _sectionHeader('Active Clients', 'See All', onTap: () => onTabSwitch(1))),
          SliverList(delegate: SliverChildBuilderDelegate((_, i) => _clientCard(_clients[i]), childCount: _clients.length)),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext ctx) {
    return SliverAppBar(
      expandedHeight: MediaQuery.of(ctx).padding.top + 160,
      pinned: true,
      backgroundColor: _green,
      automaticallyImplyLeading: false,
      title: Text('Counselor', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
      actions: [
        IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.white), onPressed: () {}),
        PopupMenuButton<String>(
          offset: const Offset(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          onSelected: (v) { if (v == 'logout') _logout(ctx); },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'profile', child: Row(children: [const Icon(Icons.person_outline_rounded, size: 18), const SizedBox(width: 10), Text('My Profile', style: GoogleFonts.inter(fontSize: 13))])),
            const PopupMenuDivider(),
            PopupMenuItem(value: 'logout', child: Row(children: [const Icon(Icons.logout_rounded, size: 18, color: _green), const SizedBox(width: 10), Text('Log Out', style: GoogleFonts.inter(fontSize: 13, color: _green, fontWeight: FontWeight.w600))]))
          ],
          child: Container(margin: const EdgeInsets.only(right: 12), child: const CircleAvatar(radius: 16, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white, size: 18))),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF27AE60), Color(0xFF2ECC71)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good Morning 👋', style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
              const SizedBox(height: 4),
              Text('Ms. Priya Mehta', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 8),
              Row(children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)), child: Text('Counselor', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white))),
                const SizedBox(width: 8),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)), child: const Text('🟢 Available', style: TextStyle(fontSize: 11, color: Colors.white))),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStats() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(children: [
        _statCard('Sessions\nToday', '4', Icons.event_outlined, _orange),
        const SizedBox(width: 10),
        _statCard('Active\nClients', '18', Icons.people_outline, _purple),
        const SizedBox(width: 10),
        _statCard('Completed\nGoals', '32', Icons.check_circle_outline, _green),
        const SizedBox(width: 10),
        _statCard('This Month', '₹36K', Icons.account_balance_wallet_outlined, _blue),
      ]),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))]),
        child: Column(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.inter(fontSize: 9, color: _textMid, height: 1.3), textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  Widget _buildMoodInsight() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF27AE60), Color(0xFF2ECC71)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(Icons.insights_rounded, color: Colors.white, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Client Progress Insight', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text('78% of your clients report feeling better this week 🎉', style: GoogleFonts.inter(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.9))),
        ])),
      ]),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      ('New\nSession', Icons.add_circle_outline_rounded, _orange),
      ('Client\nProgress', Icons.bar_chart_rounded, _purple),
      ('Resources', Icons.library_books_outlined, _blue),
      ('Earnings', Icons.account_balance_wallet_outlined, _green),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Quick Actions', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
        const SizedBox(height: 12),
        Row(children: actions.map((a) => Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))]),
            child: Column(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: a.$3.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: Icon(a.$2, color: a.$3, size: 20)),
              const SizedBox(height: 6),
              Text(a.$1, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.w600, color: _textDark, height: 1.3), textAlign: TextAlign.center),
            ]),
          ),
        )).toList()),
      ]),
    );
  }

  Widget _sectionHeader(String title, String action, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(children: [
        Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
        const Spacer(),
        GestureDetector(onTap: onTap, child: Text(action, style: GoogleFonts.inter(fontSize: 12, color: _green, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _sessionCard(_Session s) {
    final isPending = s.status == 'Pending';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Row(children: [
        CircleAvatar(radius: 22, backgroundColor: s.avatarColor.withValues(alpha: 0.15), child: Text(s.initials, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: s.avatarColor))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.clientName, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
          const SizedBox(height: 3),
          Text(s.focus, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
          const SizedBox(height: 3),
          Row(children: [
            Icon(Icons.access_time_rounded, size: 11, color: _textMid),
            const SizedBox(width: 3),
            Text(s.time, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
            const SizedBox(width: 8),
            Text('Session #${s.sessionNo}', style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
          ]),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: isPending ? _amber.withValues(alpha: 0.1) : _green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Text(s.status, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.bold, color: isPending ? _amber : _green))),
          const SizedBox(height: 6),
          ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: _green, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Start', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white))),
        ]),
      ]),
    );
  }

  Widget _clientCard(_Client c) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Row(children: [
        CircleAvatar(radius: 22, backgroundColor: c.avatarColor.withValues(alpha: 0.15), child: Text(c.initials, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: c.avatarColor))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
          const SizedBox(height: 3),
          Text(c.goal, style: GoogleFonts.inter(fontSize: 11, color: _textMid), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: c.pct, minHeight: 5, backgroundColor: const Color(0xFFEEEEEE), valueColor: AlwaysStoppedAnimation(c.progressColor)))),
            const SizedBox(width: 8),
            Text(c.progress, style: GoogleFonts.inter(fontSize: 9.5, color: _textMid)),
          ]),
        ])),
        const SizedBox(width: 10),
        GestureDetector(onTap: () {}, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(border: Border.all(color: const Color(0xFFDDE2ED)), borderRadius: BorderRadius.circular(8)), child: Text('Notes', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: _textDark)))),
      ]),
    );
  }

  Widget _buildTherapyToolkit() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _green.withValues(alpha: 0.15)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(color: _green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.spa_outlined, color: _green, size: 18)),
            const SizedBox(width: 10),
            Text('Therapy Toolkit', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
          ]),
          const SizedBox(height: 4),
          Text('Evidence-based tools for your counseling sessions', style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
          const SizedBox(height: 14),
          Row(children: [
            _therapyTool('CBT\nExercises', Icons.psychology_outlined, _green),
            const SizedBox(width: 10),
            _therapyTool('Journaling\nPrompts', Icons.edit_note_rounded, _purple),
            const SizedBox(width: 10),
            _therapyTool('Breathing\nGuides', Icons.air_rounded, _blue),
            const SizedBox(width: 10),
            _therapyTool('Crisis\nAssessment', Icons.warning_amber_rounded, _amber),
          ]),
        ]),
      ),
    );
  }

  Widget _therapyTool(String label, IconData icon, Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: () {},
        child: Column(children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 22)),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w600, color: _textDark, height: 1.3), textAlign: TextAlign.center),
        ]),
      ),
    );
  }

  void _logout(BuildContext ctx) {
    showDialog(context: ctx, builder: (_) => AlertDialog(      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Log Out?', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: _textDark)),
      content: Text('Are you sure you want to log out?', style: GoogleFonts.inter(color: _textMid)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.inter(color: _textMid))),
        ElevatedButton(onPressed: () { Navigator.pop(ctx); Provider.of<AuthProvider>(ctx, listen: false).logout(); Navigator.pushAndRemoveUntil(ctx, MaterialPageRoute(builder: (_) => const PortalSelectionScreen()), (_) => false); }, style: ElevatedButton.styleFrom(backgroundColor: _green, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), child: Text('Log Out', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white))),
      ],
    ));
  }
}