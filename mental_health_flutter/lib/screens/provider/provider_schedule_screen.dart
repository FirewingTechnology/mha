import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _orange = Color(0xFFFF6B35);
const _green = Color(0xFF27AE60);
const _bg = Color(0xFFF7F8FC);
const _textDark = Color(0xFF1A2340);
const _textMid = Color(0xFF5A6B7A);
const _purple = Color(0xFF9B59B6);
const _blue = Color(0xFF2980B9);
const _amber = Color(0xFFE67E22);

class _Slot {
  final String clientName, initials, time, date, type, status, duration;
  final Color avatarColor;
  const _Slot({required this.clientName, required this.initials, required this.time, required this.date, required this.type, required this.status, required this.duration, required this.avatarColor});
}

const _slots = [
  _Slot(clientName: 'Rahul Mehta', initials: 'RM', time: '10:00 AM', date: 'Today', type: 'Video Call', status: 'Confirmed', duration: '45 min', avatarColor: _orange),
  _Slot(clientName: 'Priya Sharma', initials: 'PS', time: '11:30 AM', date: 'Today', type: 'In-Person', status: 'Confirmed', duration: '60 min', avatarColor: _purple),
  _Slot(clientName: 'Aditya Kumar', initials: 'AK', time: '2:00 PM', date: 'Today', type: 'Video Call', status: 'Pending', duration: '30 min', avatarColor: _blue),
  _Slot(clientName: 'Neha Singh', initials: 'NS', time: '4:30 PM', date: 'Today', type: 'Chat', status: 'Confirmed', duration: '45 min', avatarColor: _green),
  _Slot(clientName: 'Vikram Joshi', initials: 'VJ', time: '10:00 AM', date: 'Tomorrow', type: 'Video Call', status: 'Confirmed', duration: '60 min', avatarColor: _blue),
  _Slot(clientName: 'Ananya Rao', initials: 'AR', time: '12:00 PM', date: 'Tomorrow', type: 'In-Person', status: 'Confirmed', duration: '45 min', avatarColor: _green),
  _Slot(clientName: 'Meena Pillai', initials: 'MP', time: '3:30 PM', date: 'Mar 4', type: 'Video Call', status: 'Confirmed', duration: '30 min', avatarColor: _purple),
  _Slot(clientName: 'Sameer Gupta', initials: 'SG', time: '5:00 PM', date: 'Mar 4', type: 'Chat', status: 'Pending', duration: '45 min', avatarColor: _amber),
];

class ProviderScheduleScreen extends StatefulWidget {
  final String role;
  const ProviderScheduleScreen({super.key, required this.role});

  @override
  State<ProviderScheduleScreen> createState() => _ProviderScheduleScreenState();
}

class _ProviderScheduleScreenState extends State<ProviderScheduleScreen> {
  int _dayIdx = 0;
  final _days = ['Today', 'Tomorrow', 'Mar 4', 'Mar 5', 'Mar 6'];

  Color get _accent => widget.role == 'buddy' ? _green : _orange;

  String get _title {
    switch (widget.role) {
      case 'buddy': return 'My Sessions';
      default: return 'Schedule';
    }
  }

  List<_Slot> get _daySlots => _slots.where((s) => s.date == _days[_dayIdx]).toList();

  @override
  Widget build(BuildContext context) {
    final accent = _accent;
    return Scaffold(
      backgroundColor: _bg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: accent,
            automaticallyImplyLeading: false,
            title: Text(_title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
            actions: [
              IconButton(icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white), tooltip: 'Add Slot', onPressed: () {}),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(102),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Month header row
                  Container(
                    color: accent,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: Row(children: [
                      const Icon(Icons.calendar_today_rounded, color: Colors.white70, size: 15),
                      const SizedBox(width: 8),
                      Text('March 2026', style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.white)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                        child: Text('${_slots.where((s) => s.date == "Today").length} today', style: GoogleFonts.inter(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w500)),
                      ),
                    ]),
                  ),
                  // Day picker chips
                  Container(
                    color: Colors.white,
                    height: 50,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _days.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final active = _dayIdx == i;
                        return GestureDetector(
                          onTap: () => setState(() => _dayIdx = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                            decoration: BoxDecoration(color: active ? accent : accent.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)),
                            child: Text(_days[i], style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: active ? Colors.white : accent)),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        body: _daySlots.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.event_available_rounded, size: 56, color: accent.withValues(alpha: 0.3)),
                const SizedBox(height: 12),
                Text('No sessions on ${_days[_dayIdx]}', style: GoogleFonts.inter(fontSize: 14, color: _textMid)),
                const SizedBox(height: 8),
                ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: accent, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text('Add Availability', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white))),
              ]))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                children: [
                  _summaryRow(accent),
                  const SizedBox(height: 16),
                  ..._daySlots.map((s) => _slotCard(s, accent)),
                ],
              ),
      ),
    );
  }

  Widget _summaryRow(Color accent) {
    final confirmed = _daySlots.where((s) => s.status == 'Confirmed').length;
    final pending = _daySlots.where((s) => s.status == 'Pending').length;
    return Row(children: [
      _summaryChip('$confirmed Confirmed', _green),
      const SizedBox(width: 10),
      _summaryChip('$pending Pending', _amber),
      const SizedBox(width: 10),
      _summaryChip('${_daySlots.length} Total', accent),
    ]);
  }

  Widget _summaryChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w600, color: color)),
    );
  }

  Widget _slotCard(_Slot s, Color accent) {
    final isPending = s.status == 'Pending';
    final isVideo = s.type == 'Video Call';
    final isChat = s.type == 'Chat';
    final typeIcon = isVideo ? Icons.videocam_outlined : isChat ? Icons.chat_bubble_outline_rounded : Icons.location_on_outlined;
    final typeColor = isVideo ? _blue : isChat ? _green : _orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))]),
      child: IntrinsicHeight(
        child: Row(children: [
          Container(width: 4, decoration: BoxDecoration(color: s.avatarColor, borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), bottomLeft: Radius.circular(18)))),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  CircleAvatar(radius: 20, backgroundColor: s.avatarColor.withValues(alpha: 0.15), child: Text(s.initials, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: s.avatarColor))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.clientName, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
                    const SizedBox(height: 2),
                    Row(children: [
                      Icon(Icons.access_time_rounded, size: 11, color: _textMid),
                      const SizedBox(width: 3),
                      Text('${s.time} · ${s.duration}', style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
                    ]),
                  ])),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: isPending ? _amber.withValues(alpha: 0.1) : _green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Text(s.status, style: GoogleFonts.inter(fontSize: 9.5, fontWeight: FontWeight.bold, color: isPending ? _amber : _green))),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: typeColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(typeIcon, size: 11, color: typeColor), const SizedBox(width: 4), Text(s.type, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: typeColor))])),
                  const Spacer(),
                  if (isPending) ...[
                    OutlinedButton(onPressed: () {}, style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.red.shade200), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Decline', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.red))),
                    const SizedBox(width: 8),
                    ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: accent, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Accept', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white))),
                  ] else
                    ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: accent, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Join Session', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white))),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
