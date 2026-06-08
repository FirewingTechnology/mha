import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../patient/find_professional_screen.dart';

class _DSession {
  final String id, helperName, role, date, time, type, status;
  const _DSession({
    required this.id,
    required this.helperName,
    required this.role,
    required this.date,
    required this.time,
    required this.type,
    required this.status,
  });
}

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});
  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  static const _primary = Color(0xFFFF6B35);
  static const _green = Color(0xFF27AE60);
  static const _bg = Color(0xFFF7F8FC);
  static const _textDark = Color(0xFF1A2340);
  static const _textMid = Color(0xFF5A6B7A);

  final List<_DSession> _upcoming = const [
    _DSession(id: 'S1', helperName: 'Dr. Aryan Sharma',  role: 'Psychiatrist', date: 'Today, Feb 27',   time: '3:00 PM',  type: 'video', status: 'confirmed'),
    _DSession(id: 'S2', helperName: 'Ms. Ananya Singh',  role: 'Counsellor',   date: 'Feb 28',          time: '11:30 AM', type: 'audio', status: 'confirmed'),
    _DSession(id: 'S3', helperName: 'Aisha (Peer Buddy)', role: 'Buddy',       date: 'Mar 1',           time: '5:00 PM',  type: 'chat',  status: 'pending'),
    _DSession(id: 'S4', helperName: 'Dr. Priya Kapoor',  role: 'Psychiatrist', date: 'Mar 3',           time: '10:00 AM', type: 'video', status: 'confirmed'),
  ];

  final List<_DSession> _past = const [
    _DSession(id: 'P1', helperName: 'Dr. Rahul Mehta',   role: 'Psychiatrist', date: 'Feb 20', time: '2:00 PM',  type: 'video', status: 'completed'),
    _DSession(id: 'P2', helperName: 'Mr. Karan Gupta',   role: 'Counsellor',   date: 'Feb 15', time: '4:00 PM',  type: 'audio', status: 'completed'),
    _DSession(id: 'P3', helperName: 'Rohan (Peer Buddy)', role: 'Buddy',       date: 'Feb 10', time: '6:00 PM',  type: 'chat',  status: 'completed'),
    _DSession(id: 'P4', helperName: 'Dr. Sneha Roy',     role: 'Psychiatrist', date: 'Jan 28', time: '11:00 AM', type: 'video', status: 'cancelled'),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final sessions = _tabCtrl.index == 0 ? _upcoming : _past;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('My Sessions', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
        centerTitle: false,
        bottom: TabBar(
          controller: _tabCtrl,
          onTap: (_) => setState(() {}),
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
          unselectedLabelStyle: GoogleFonts.inter(fontSize: 13),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: _tabCtrl,
        builder: (_, __) {
          final list = _tabCtrl.index == 0 ? _upcoming : _past;
          return list.isEmpty
              ? Center(child: Text('No sessions', style: GoogleFonts.inter(color: _textMid)))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _sessionCard(list[i]),
                );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _primary,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindProfessionalScreen())),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Book New', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget _sessionCard(_DSession s) {
    final roleColors = {'Psychiatrist': _primary, 'Counsellor': _green, 'Buddy': const Color(0xFF9B59B6)};
    final typeIcons = {'video': Icons.videocam_rounded, 'audio': Icons.call_rounded, 'chat': Icons.chat_bubble_rounded};
    final statusData = {
      'confirmed': {'label': 'Confirmed', 'color': _green},
      'pending':   {'label': 'Pending',   'color': const Color(0xFFF39C12)},
      'completed': {'label': 'Completed', 'color': const Color(0xFF2980B9)},
      'cancelled': {'label': 'Cancelled', 'color': Colors.red},
    };
    final roleColor = roleColors[s.role] ?? _primary;
    final sd = statusData[s.status] ?? {'label': s.status, 'color': Colors.grey};
    final isUpcoming = s.status == 'confirmed' || s.status == 'pending';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: roleColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.person_rounded, color: roleColor, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.helperName, style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(color: roleColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                          child: Text(s.role, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.w700, color: roleColor)),
                        ),
                        const SizedBox(width: 6),
                        Icon(typeIcons[s.type] ?? Icons.chat, size: 12, color: const Color(0xFF5A6B7A)),
                        const SizedBox(width: 3),
                        Text(s.type[0].toUpperCase() + s.type.substring(1), style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF5A6B7A))),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (sd['color'] as Color).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(sd['label'] as String, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: sd['color'] as Color)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: const Color(0xFFF7F8FC), borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _infoChip(Icons.calendar_today_rounded, s.date),
                Container(width: 1, height: 20, color: const Color(0xFFDDE2ED)),
                _infoChip(Icons.access_time_rounded, s.time),
              ],
            ),
          ),
          if (isUpcoming) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: roleColor),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: Text('Reschedule', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: roleColor)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: roleColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      elevation: 0,
                    ),
                    child: Text('Join Now', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: const Color(0xFF5A6B7A)),
        const SizedBox(width: 5),
        Text(text, style: GoogleFonts.inter(fontSize: 11.5, color: const Color(0xFF1A2340), fontWeight: FontWeight.w500)),
      ],
    );
  }
}
