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

class _CoachSession {
  final String clientName, time, topic, status, initials;
  final Color avatarColor;
  const _CoachSession({required this.clientName, required this.time, required this.topic, required this.status, required this.initials, required this.avatarColor});
}

class _CoachClient {
  final String name, goal, stage, initials;
  final Color avatarColor, progressColor;
  final double pct;
  final int goalsCompleted, totalGoals;
  const _CoachClient({required this.name, required this.goal, required this.stage, required this.initials, required this.avatarColor, required this.progressColor, required this.pct, required this.goalsCompleted, required this.totalGoals});
}

final _todaySessions = [
  const _CoachSession(clientName: 'Sameer Gupta', time: '10:00 AM', topic: 'Leadership Development', status: 'Confirmed', initials: 'SG', avatarColor: _orange),
  const _CoachSession(clientName: 'Divya Krishnan', time: '12:00 PM', topic: 'Productivity & Focus', status: 'Confirmed', initials: 'DK', avatarColor: _purple),
  const _CoachSession(clientName: 'Ravi Patel', time: '3:00 PM', topic: 'Work-Life Balance', status: 'Pending', initials: 'RP', avatarColor: _blue),
];

final _clients = [
  const _CoachClient(name: 'Sameer Gupta', goal: 'Lead a team of 20', stage: 'Growth Phase', initials: 'SG', avatarColor: _orange, progressColor: _orange, pct: 0.70, goalsCompleted: 7, totalGoals: 10),
  const _CoachClient(name: 'Divya Krishnan', goal: 'Launch a startup', stage: 'Ideation', initials: 'DK', avatarColor: _purple, progressColor: _purple, pct: 0.35, goalsCompleted: 3, totalGoals: 8),
  const _CoachClient(name: 'Natasha Roy', goal: 'Career transition to PM', stage: 'Skill Building', initials: 'NR', avatarColor: _green, progressColor: _green, pct: 0.55, goalsCompleted: 5, totalGoals: 9),
];

class BusinessCoachHome extends StatelessWidget {
  final void Function(int) onTabSwitch;
  const BusinessCoachHome({super.key, required this.onTabSwitch});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _buildHeader(context),
          SliverToBoxAdapter(child: _buildStats()),
          SliverToBoxAdapter(child: _buildGoalBanner()),
          SliverToBoxAdapter(child: _buildSmartGoals()),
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
      backgroundColor: _orange,
      automaticallyImplyLeading: false,
      title: Text('Business Coach', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
      actions: [
        IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.white), onPressed: () {}),
        PopupMenuButton<String>(
          offset: const Offset(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          onSelected: (v) { if (v == 'logout') _logout(ctx); },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'profile', child: Row(children: [const Icon(Icons.person_outline_rounded, size: 18), const SizedBox(width: 10), Text('My Profile', style: GoogleFonts.inter(fontSize: 13))])),
            const PopupMenuDivider(),
            PopupMenuItem(value: 'logout', child: Row(children: [const Icon(Icons.logout_rounded, size: 18, color: _orange), const SizedBox(width: 10), Text('Log Out', style: GoogleFonts.inter(fontSize: 13, color: _orange, fontWeight: FontWeight.w600))])),
          ],
          child: Container(margin: const EdgeInsets.only(right: 12), child: const CircleAvatar(radius: 16, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white, size: 18))),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Good Morning 👋', style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
            const SizedBox(height: 4),
            Text('Mr. Arjun Kapoor', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Row(children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)), child: Text('Business Coach', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white))),
              const SizedBox(width: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)), child: const Text('🟢 Available', style: TextStyle(fontSize: 11, color: Colors.white))),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _buildStats() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(children: [
        _statCard('Sessions\nToday', '3', Icons.event_outlined, _orange),
        const SizedBox(width: 10),
        _statCard('Active\nClients', '12', Icons.people_outline, _purple),
        const SizedBox(width: 10),
        _statCard('Goals\nCompleted', '45', Icons.flag_outlined, _green),
        const SizedBox(width: 10),
        _statCard('This Month', '₹52K', Icons.account_balance_wallet_outlined, _blue),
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

  Widget _buildGoalBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2980B9), Color(0xFF5499C7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("Client Achievement Highlight", style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text('Sameer Gupta achieved his Q1 leadership goal ahead of schedule! 🏆', style: GoogleFonts.inter(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.9))),
        ])),
      ]),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      ('Goal\nTracker', Icons.track_changes_outlined, _orange),
      ('Resources', Icons.library_books_outlined, _purple),
      ('Reports', Icons.bar_chart_rounded, _blue),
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
        GestureDetector(onTap: onTap, child: Text(action, style: GoogleFonts.inter(fontSize: 12, color: _orange, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _sessionCard(_CoachSession s) {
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
          Text(s.topic, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
          const SizedBox(height: 3),
          Row(children: [
            Icon(Icons.access_time_rounded, size: 11, color: _textMid),
            const SizedBox(width: 3),
            Text(s.time, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
          ]),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: isPending ? _amber.withValues(alpha: 0.1) : _green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Text(s.status, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.bold, color: isPending ? _amber : _green))),
          const SizedBox(height: 6),
          ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: _orange, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Start', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white))),
        ]),
      ]),
    );
  }

  Widget _clientCard(_CoachClient c) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Row(children: [
        CircleAvatar(radius: 22, backgroundColor: c.avatarColor.withValues(alpha: 0.15), child: Text(c.initials, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: c.avatarColor))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(c.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
            const SizedBox(width: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: _blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)), child: Text(c.stage, style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w600, color: _blue))),
          ]),
          const SizedBox(height: 3),
          Text(c.goal, style: GoogleFonts.inter(fontSize: 11, color: _textMid), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: c.pct, minHeight: 5, backgroundColor: const Color(0xFFEEEEEE), valueColor: AlwaysStoppedAnimation(c.progressColor)))),
            const SizedBox(width: 8),
            Text('${c.goalsCompleted}/${c.totalGoals} goals', style: GoogleFonts.inter(fontSize: 9.5, color: _textMid)),
          ]),
        ])),
        const SizedBox(width: 10),
        GestureDetector(onTap: () {}, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(border: Border.all(color: const Color(0xFFDDE2ED)), borderRadius: BorderRadius.circular(8)), child: Text('Goals', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: _textDark)))),
      ]),
    );
  }

  Widget _buildSmartGoals() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _orange.withValues(alpha: 0.15)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              Container(width: 32, height: 32, decoration: BoxDecoration(color: _orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.track_changes_outlined, color: _orange, size: 18)),
              const SizedBox(width: 10),
              Text('SMART Goals Board', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
            ]),
            Text('This Week', style: GoogleFonts.inter(fontSize: 11, color: _orange, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 14),
          _goalRow('Specific Goals', 'Clearly defined objectives', 9, 12, _orange),
          const SizedBox(height: 10),
          _goalRow('Measurable KPIs', 'Progress metrics tracked', 7, 12, _purple),
          const SizedBox(height: 10),
          _goalRow('Milestones Hit', 'Achievements this cycle', 45, 60, _green),
        ]),
      ),
    );
  }

  Widget _goalRow(String label, String sub, int done, int total, Color color) {
    return Row(children: [
      SizedBox(width: 100, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: _textDark)),
        Text(sub, style: GoogleFonts.inter(fontSize: 9, color: _textMid)),
      ])),
      const SizedBox(width: 10),
      Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: done / total, minHeight: 7, backgroundColor: const Color(0xFFEEEEEE), valueColor: AlwaysStoppedAnimation(color)))),
      const SizedBox(width: 10),
      Text('$done/$total', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
    ]);
  }

  void _logout(BuildContext ctx) {
    showDialog(context: ctx, builder: (_) => AlertDialog(      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Log Out?', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: _textDark)),
      content: Text('Are you sure you want to log out?', style: GoogleFonts.inter(color: _textMid)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.inter(color: _textMid))),
        ElevatedButton(onPressed: () { Navigator.pop(ctx); Provider.of<AuthProvider>(ctx, listen: false).logout(); Navigator.pushAndRemoveUntil(ctx, MaterialPageRoute(builder: (_) => const PortalSelectionScreen()), (_) => false); }, style: ElevatedButton.styleFrom(backgroundColor: _orange, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))), child: Text('Log Out', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white))),
      ],
    ));
  }
}