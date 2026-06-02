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

class _ClientItem {
  final String name, subtitle, lastSeen, status, initials, tag;
  final Color avatarColor, statusColor;
  final double progress;
  final int sessions;
  const _ClientItem({required this.name, required this.subtitle, required this.lastSeen, required this.status, required this.initials, required this.tag, required this.avatarColor, required this.statusColor, required this.progress, required this.sessions});
}

const _allClients = [
  _ClientItem(name: 'Rahul Mehta', subtitle: 'Major Depression', lastSeen: 'Today', status: 'Active', tag: 'High Priority', initials: 'RM', avatarColor: _orange, statusColor: _green, progress: 0.65, sessions: 12),
  _ClientItem(name: 'Priya Sharma', subtitle: 'Generalised Anxiety', lastSeen: '2 days ago', status: 'Active', tag: 'Regular', initials: 'PS', avatarColor: _purple, statusColor: _green, progress: 0.45, sessions: 7),
  _ClientItem(name: 'Vikram Joshi', subtitle: 'PTSD', lastSeen: '5 days ago', status: 'Active', tag: 'Regular', initials: 'VJ', avatarColor: _blue, statusColor: _green, progress: 0.78, sessions: 20),
  _ClientItem(name: 'Ananya Rao', subtitle: 'Stress Management', lastSeen: 'Today', status: 'Active', tag: 'New', initials: 'AR', avatarColor: _green, statusColor: _green, progress: 0.20, sessions: 2),
  _ClientItem(name: 'Karan Verma', subtitle: 'Social Anxiety', lastSeen: '1 week ago', status: 'On Hold', tag: 'On Hold', initials: 'KV', avatarColor: _amber, statusColor: _amber, progress: 0.50, sessions: 9),
  _ClientItem(name: 'Meena Pillai', subtitle: 'Burnout Recovery', lastSeen: '3 days ago', status: 'Active', tag: 'Regular', initials: 'MP', avatarColor: _purple, statusColor: _green, progress: 0.60, sessions: 14),
  _ClientItem(name: 'Divya Krishnan', subtitle: 'Career Anxiety', lastSeen: '2 weeks ago', status: 'Completed', tag: 'Completed', initials: 'DK', avatarColor: _blue, statusColor: Color(0xFF95A5A6), progress: 1.0, sessions: 10),
  _ClientItem(name: 'Sameer Gupta', subtitle: 'Leadership Stress', lastSeen: 'Today', status: 'Active', tag: 'New', initials: 'SG', avatarColor: _orange, statusColor: _green, progress: 0.15, sessions: 1),
];

class ProviderClientsScreen extends StatefulWidget {
  final String role;
  const ProviderClientsScreen({super.key, required this.role});

  @override
  State<ProviderClientsScreen> createState() => _ProviderClientsScreenState();
}

class _ProviderClientsScreenState extends State<ProviderClientsScreen> {
  String _filter = 'All';
  String _search = '';
  final _filters = ['All', 'Active', 'New', 'On Hold', 'Completed'];

  String get _title {
    switch (widget.role) {
      case 'psychiatrist': return 'My Patients';
      case 'buddy': return 'My Connections';
      default: return 'My Clients';
    }
  }

  Color get _accent => widget.role == 'buddy' ? _green : _orange;

  List<_ClientItem> get _filtered {
    var list = _allClients.where((c) {
      if (_search.isNotEmpty && !c.name.toLowerCase().contains(_search.toLowerCase())) return false;
      if (_filter == 'All') return true;
      return c.tag == _filter || c.status == _filter;
    }).toList();
    return list;
  }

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
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(104),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Search bar — white background, dark text
                  Container(
                    color: accent,
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: Row(children: [
                        const SizedBox(width: 14),
                        Icon(Icons.search_rounded, color: accent, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _search = v),
                            style: GoogleFonts.inter(fontSize: 13.5, color: _textDark),
                            decoration: InputDecoration(
                              hintText: 'Search ${widget.role == "psychiatrist" ? "patients" : "clients"}...',
                              hintStyle: GoogleFonts.inter(color: _textMid, fontSize: 13.5),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                  // Filter chips
                  Container(
                    color: Colors.white,
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: _filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final f = _filters[i];
                        final active = _filter == f;
                        return GestureDetector(
                          onTap: () => setState(() => _filter = f),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                            decoration: BoxDecoration(
                              color: active ? accent : accent.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(f, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: active ? Colors.white : accent)),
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
        body: _filtered.isEmpty
            ? Center(child: Text('No ${widget.role == "psychiatrist" ? "patients" : "clients"} found.', style: GoogleFonts.inter(color: _textMid)))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                itemCount: _filtered.length,
                itemBuilder: (_, i) => _clientCard(_filtered[i]),
              ),
      ),
    );
  }

  Widget _clientCard(_ClientItem c) {
    final accent = _accent;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 24, backgroundColor: c.avatarColor.withValues(alpha: 0.15), child: Text(c.initials, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: c.avatarColor))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
            const SizedBox(height: 3),
            Text(c.subtitle, style: GoogleFonts.inter(fontSize: 11.5, color: _textMid)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: c.statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Text(c.status, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: c.statusColor))),
            const SizedBox(height: 4),
            Text(c.lastSeen, style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
          ]),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: c.progress, minHeight: 6, backgroundColor: const Color(0xFFEEEEEE), valueColor: AlwaysStoppedAnimation(c.avatarColor)))),
          const SizedBox(width: 8),
          Text('${(c.progress * 100).toInt()}% progress', style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.event_outlined, size: 12, color: _textMid),
          const SizedBox(width: 4),
          Text('${c.sessions} sessions', style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
          const Spacer(),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFDDE2ED)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            child: Text('View Profile', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: _textDark)),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: accent, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            child: Text(widget.role == 'buddy' ? 'Chat' : 'Schedule', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ]),
      ]),
    );
  }
}
