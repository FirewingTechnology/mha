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

class _Appointment {
  final String patientName, time, type, status, initials;
  final Color avatarColor;
  const _Appointment({required this.patientName, required this.time, required this.type, required this.status, required this.initials, required this.avatarColor});
}

class _Patient {
  final String name, condition, lastVisit, initials;
  final Color avatarColor;
  final double progress;
  const _Patient({required this.name, required this.condition, required this.lastVisit, required this.initials, required this.avatarColor, required this.progress});
}

final _todayAppts = [
  const _Appointment(patientName: 'Rahul Mehta', time: '10:00 AM', type: 'Video Call', status: 'Confirmed', initials: 'RM', avatarColor: _orange),
  const _Appointment(patientName: 'Priya Sharma', time: '11:30 AM', type: 'In-Person', status: 'Confirmed', initials: 'PS', avatarColor: _purple),
  const _Appointment(patientName: 'Aditya Kumar', time: '2:00 PM', type: 'Video Call', status: 'Pending', initials: 'AK', avatarColor: _blue),
  const _Appointment(patientName: 'Neha Singh', time: '4:30 PM', type: 'In-Person', status: 'Confirmed', initials: 'NS', avatarColor: _green),
];

final _recentPatients = [
  const _Patient(name: 'Rahul Mehta', condition: 'Major Depression', lastVisit: 'Today', initials: 'RM', avatarColor: _orange, progress: 0.65),
  const _Patient(name: 'Priya Sharma', condition: 'Generalised Anxiety', lastVisit: '2 days ago', initials: 'PS', avatarColor: _purple, progress: 0.45),
  const _Patient(name: 'Vikram Joshi', condition: 'PTSD', lastVisit: '5 days ago', initials: 'VJ', avatarColor: _blue, progress: 0.78),
];

class PsychiatristHome extends StatelessWidget {
  final void Function(int) onTabSwitch;
  const PsychiatristHome({super.key, required this.onTabSwitch});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _buildHeader(context),
          SliverToBoxAdapter(child: _buildStats()),
          SliverToBoxAdapter(child: _buildQuickActions(context)),
          SliverToBoxAdapter(child: _buildClinicalTools()),
          SliverToBoxAdapter(child: _sectionHeader('Today\'s Appointments', '${_todayAppts.length} scheduled', onTap: () => onTabSwitch(2))),
          SliverList(delegate: SliverChildBuilderDelegate((_, i) => _apptCard(_todayAppts[i]), childCount: _todayAppts.length)),
          SliverToBoxAdapter(child: _sectionHeader('Recent Patients', 'See All', onTap: () => onTabSwitch(1))),
          SliverList(delegate: SliverChildBuilderDelegate((_, i) => _patientCard(_recentPatients[i]), childCount: _recentPatients.length)),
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
      title: Text('Psychiatrist', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good Morning 👋', style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
              const SizedBox(height: 4),
              Text('Dr. Sarah Johnson', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 8),
              Row(children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)), child: Text('Psychiatrist', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white))),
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
        _statCard('Patients\nToday', '6', Icons.event_available_outlined, _orange),
        const SizedBox(width: 10),
        _statCard('Total\nPatients', '24', Icons.people_outline_rounded, _purple),
        const SizedBox(width: 10),
        _statCard('Rating', '4.9★', Icons.star_outline_rounded, _green),
        const SizedBox(width: 10),
        _statCard('This Month', '₹48K', Icons.account_balance_wallet_outlined, _blue),
      ]),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
        ),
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

  Widget _buildQuickActions(BuildContext ctx) {
    final actions = [
      ('New\nPrescription', Icons.medication_outlined, _orange),
      ('Patient\nRecords', Icons.folder_shared_outlined, _purple),
      ('Chat\nRequests', Icons.chat_bubble_outline_rounded, _blue),
      ('My\nEarnings', Icons.account_balance_wallet_outlined, _green),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Actions', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
          const SizedBox(height: 12),
          Row(
            children: actions.map((a) => Expanded(
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                  child: Column(children: [
                    Container(width: 42, height: 42, decoration: BoxDecoration(color: a.$3.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: Icon(a.$2, color: a.$3, size: 20)),
                    const SizedBox(height: 6),
                    Text(a.$1, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.w600, color: _textDark, height: 1.3), textAlign: TextAlign.center),
                  ]),
                ),
              ),
            )).toList(),
          ),
        ],
      ),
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

  Widget _apptCard(_Appointment a) {
    final isVideo = a.type == 'Video Call';
    final isPending = a.status == 'Pending';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        CircleAvatar(radius: 22, backgroundColor: a.avatarColor.withValues(alpha: 0.15), child: Text(a.initials, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: a.avatarColor))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.patientName, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
            const SizedBox(height: 3),
            Row(children: [
              Icon(isVideo ? Icons.videocam_outlined : Icons.location_on_outlined, size: 12, color: _textMid),
              const SizedBox(width: 4),
              Text(a.type, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
              const SizedBox(width: 8),
              Icon(Icons.access_time_rounded, size: 12, color: _textMid),
              const SizedBox(width: 4),
              Text(a.time, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
            ]),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: isPending ? _orange.withValues(alpha: 0.1) : _green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text(a.status, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.bold, color: isPending ? _orange : _green)),
          ),
          const SizedBox(height: 6),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: _orange, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            child: Text('Join', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ]),
      ]),
    );
  }

  Widget _patientCard(_Patient p) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        CircleAvatar(radius: 22, backgroundColor: p.avatarColor.withValues(alpha: 0.15), child: Text(p.initials, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: p.avatarColor))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
            const SizedBox(height: 3),
            Text(p.condition, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: p.progress, minHeight: 5, backgroundColor: const Color(0xFFEEEEEE), valueColor: AlwaysStoppedAnimation(p.avatarColor)))),
              const SizedBox(width: 8),
              Text('${(p.progress * 100).toInt()}%', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: p.avatarColor)),
            ]),
          ]),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(p.lastVisit, style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () {},
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(border: Border.all(color: const Color(0xFFDDE2ED)), borderRadius: BorderRadius.circular(8)), child: Text('View', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: _textDark))),
          ),
        ]),
      ]),
    );
  }

  Widget _buildClinicalTools() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _orange.withValues(alpha: 0.15)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 32, height: 32, decoration: BoxDecoration(color: _orange.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.medical_services_outlined, color: _orange, size: 18)),
            const SizedBox(width: 10),
            Text('Clinical Tools', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
          ]),
          const SizedBox(height: 4),
          Text('Manage prescriptions, diagnoses & patient records', style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
          const SizedBox(height: 14),
          Row(children: [
            _clinicalTool('E-Prescription', Icons.medication_outlined, _orange),
            const SizedBox(width: 10),
            _clinicalTool('Diagnosis Notes', Icons.note_alt_outlined, _purple),
            const SizedBox(width: 10),
            _clinicalTool('Lab Orders', Icons.science_outlined, _blue),
            const SizedBox(width: 10),
            _clinicalTool('Medication\nReview', Icons.fact_check_outlined, _green),
          ]),
        ]),
      ),
    );
  }

  Widget _clinicalTool(String label, IconData icon, Color color) {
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
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Log Out?', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: _textDark)),
        content: Text('Are you sure you want to log out?', style: GoogleFonts.inter(color: _textMid)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.inter(color: _textMid))),
          ElevatedButton(
            onPressed: () { Navigator.pop(ctx); Provider.of<AuthProvider>(ctx, listen: false).logout(); Navigator.pushAndRemoveUntil(ctx, MaterialPageRoute(builder: (_) => const PortalSelectionScreen()), (_) => false); },
            style: ElevatedButton.styleFrom(backgroundColor: _orange, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text('Log Out', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
