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
const _teal = Color(0xFF1ABC9C);

class _Connection {
  final String name, latestMessage, time, initials, status;
  final Color avatarColor;
  final bool isOnline;
  final int unread;
  const _Connection({required this.name, required this.latestMessage, required this.time, required this.initials, required this.status, required this.avatarColor, required this.isOnline, required this.unread});
}

class _CheckIn {
  final String name, mood, time, initials;
  final Color avatarColor, moodColor;
  final String moodEmoji;
  const _CheckIn({required this.name, required this.mood, required this.time, required this.initials, required this.avatarColor, required this.moodColor, required this.moodEmoji});
}

final _connections = [
  const _Connection(name: 'Rahul Mehta', latestMessage: "Thank you for checking in! 🙏", time: '10 min ago', initials: 'RM', status: 'Depression Recovery', avatarColor: _orange, isOnline: true, unread: 2),
  const _Connection(name: 'Meera Singh', latestMessage: 'I had a better day today', time: '1 hr ago', initials: 'MS', status: 'Social Anxiety', avatarColor: _purple, isOnline: true, unread: 0),
  const _Connection(name: 'Karan Verma', latestMessage: 'Can we talk tomorrow?', time: '3 hr ago', initials: 'KV', status: 'Stress Management', avatarColor: _blue, isOnline: false, unread: 1),
];

final _checkIns = [
  const _CheckIn(name: 'Rahul Mehta', mood: 'Anxious', time: 'Just now', initials: 'RM', avatarColor: _orange, moodColor: _orange, moodEmoji: '😟'),
  const _CheckIn(name: 'Meera Singh', mood: 'Better', time: '2 hr ago', initials: 'MS', avatarColor: _purple, moodColor: _green, moodEmoji: '😊'),
  const _CheckIn(name: 'Karan Verma', mood: 'Stressed', time: 'Yesterday', initials: 'KV', avatarColor: _blue, moodColor: Color(0xFFE67E22), moodEmoji: '😤'),
];

class BuddyHome extends StatelessWidget {
  final void Function(int) onTabSwitch;
  const BuddyHome({super.key, required this.onTabSwitch});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _buildHeader(context),
          SliverToBoxAdapter(child: _buildStats()),
          SliverToBoxAdapter(child: _buildImpactCard()),
          SliverToBoxAdapter(child: _buildCrisisAlert()),
          SliverToBoxAdapter(child: _buildQuickActions()),
          SliverToBoxAdapter(child: _sectionHeader('Active Connections', 'See All', onTap: () => onTabSwitch(1))),
          SliverList(delegate: SliverChildBuilderDelegate((_, i) => _connectionCard(_connections[i]), childCount: _connections.length)),
          SliverToBoxAdapter(child: _sectionHeader('Mood Check-ins', 'See All', onTap: () => onTabSwitch(2))),
          SliverList(delegate: SliverChildBuilderDelegate((_, i) => _checkInCard(_checkIns[i]), childCount: _checkIns.length)),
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
      title: Text('Peer Buddy', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
      actions: [
        IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.white), onPressed: () {}),
        PopupMenuButton<String>(
          offset: const Offset(0, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          onSelected: (v) { if (v == 'logout') _logout(ctx); },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'profile', child: Row(children: [const Icon(Icons.person_outline_rounded, size: 18), const SizedBox(width: 10), Text('My Profile', style: GoogleFonts.inter(fontSize: 13))])),
            const PopupMenuDivider(),
            PopupMenuItem(value: 'logout', child: Row(children: [const Icon(Icons.logout_rounded, size: 18, color: _green), const SizedBox(width: 10), Text('Log Out', style: GoogleFonts.inter(fontSize: 13, color: _green, fontWeight: FontWeight.w600))])),
          ],
          child: Container(margin: const EdgeInsets.only(right: 12), child: const CircleAvatar(radius: 16, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white, size: 18))),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF27AE60), Color(0xFF2ECC71)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Good Morning 👋', style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
            const SizedBox(height: 4),
            Text('Rohan Sharma', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Row(children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)), child: Text('Peer Buddy 💚', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white))),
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
        _statCard('Active\nBuddies', '8', Icons.favorite_outline_rounded, _green),
        const SizedBox(width: 10),
        _statCard('Sessions\nThis Week', '12', Icons.chat_bubble_outline_rounded, _orange),
        const SizedBox(width: 10),
        _statCard('Avg.\nRating', '4.8★', Icons.star_outline_rounded, _purple),
        const SizedBox(width: 10),
        _statCard('This Month', '₹18K', Icons.account_balance_wallet_outlined, _blue),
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

  Widget _buildImpactCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1ABC9C), Color(0xFF27AE60)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        const Icon(Icons.volunteer_activism_rounded, color: Colors.white, size: 32),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Your Impact This Week', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 4),
          Text('You\'ve helped 8 people feel less alone. Keep making a difference! 💚', style: GoogleFonts.inter(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.9), height: 1.4)),
        ])),
      ]),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      ('New\nConnection', Icons.person_add_outlined, _green),
      ('Check-ins', Icons.checklist_outlined, _orange),
      ('Resources', Icons.library_books_outlined, _blue),
      ('Earnings', Icons.account_balance_wallet_outlined, _purple),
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

  Widget _connectionCard(_Connection c) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Row(children: [
        Stack(children: [
          CircleAvatar(radius: 22, backgroundColor: c.avatarColor.withValues(alpha: 0.15), child: Text(c.initials, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: c.avatarColor))),
          if (c.isOnline) Positioned(right: 0, bottom: 0, child: Container(width: 10, height: 10, decoration: BoxDecoration(color: _green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)))),
        ]),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
          const SizedBox(height: 2),
          Text(c.status, style: GoogleFonts.inter(fontSize: 10, color: _green, fontWeight: FontWeight.w500)),
          const SizedBox(height: 3),
          Text(c.latestMessage, style: GoogleFonts.inter(fontSize: 11, color: _textMid), maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(c.time, style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
          const SizedBox(height: 6),
          if (c.unread > 0)
            Container(width: 20, height: 20, decoration: const BoxDecoration(color: _green, shape: BoxShape.circle), child: Center(child: Text('${c.unread}', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))))
          else
            ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: _green, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Chat', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))),
        ]),
      ]),
    );
  }

  Widget _checkInCard(_CheckIn c) {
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
          Row(children: [
            Text(c.moodEmoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: c.moodColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Text('Feeling ${c.mood}', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: c.moodColor))),
          ]),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(c.time, style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
          const SizedBox(height: 6),
          ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: _green, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Respond', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))),
        ]),
      ]),
    );
  }

  Widget _buildCrisisAlert() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE67E22).withValues(alpha: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFFE67E22), size: 20),
          const SizedBox(width: 8),
          Text('Crisis Support Protocol', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFFE67E22))),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFE67E22), borderRadius: BorderRadius.circular(8)), child: Text('1 Alert', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))),
        ]),
        const SizedBox(height: 8),
        Text('Rahul Mehta flagged a high-stress mood. Consider reaching out now.', style: GoogleFonts.inter(fontSize: 11.5, color: const Color(0xFF7D5C00), height: 1.4)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE67E22), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: const EdgeInsets.symmetric(vertical: 8)), child: Text('Reach Out Now', style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.white)))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFE67E22)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: const EdgeInsets.symmetric(vertical: 8)), child: Text('Crisis Resources', style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w600, color: const Color(0xFFE67E22))))),
        ]),
      ]),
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