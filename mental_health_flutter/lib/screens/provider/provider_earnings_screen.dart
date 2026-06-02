import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _orange = Color(0xFFFF6B35);
const _green = Color(0xFF27AE60);
const _bg = Color(0xFFF7F8FC);
const _textDark = Color(0xFF1A2340);
const _textMid = Color(0xFF5A6B7A);
const _purple = Color(0xFF9B59B6);
const _blue = Color(0xFF2980B9);

class _Transaction {
  final String clientName, type, date, initials;
  final double amount;
  final Color avatarColor;
  const _Transaction({required this.clientName, required this.type, required this.date, required this.initials, required this.amount, required this.avatarColor});
}

const _transactions = [
  _Transaction(clientName: 'Rahul Mehta', type: 'Video Session', date: 'Today, 10:00 AM', initials: 'RM', amount: 1200, avatarColor: _orange),
  _Transaction(clientName: 'Priya Sharma', type: 'In-Person', date: 'Today, 11:30 AM', initials: 'PS', amount: 1500, avatarColor: _purple),
  _Transaction(clientName: 'Vikram Joshi', type: 'Video Session', date: 'Yesterday', initials: 'VJ', amount: 1200, avatarColor: _blue),
  _Transaction(clientName: 'Ananya Rao', type: 'Chat Session', date: 'Feb 28', initials: 'AR', amount: 800, avatarColor: _green),
  _Transaction(clientName: 'Meena Pillai', type: 'In-Person', date: 'Feb 27', initials: 'MP', amount: 1500, avatarColor: _purple),
  _Transaction(clientName: 'Sameer Gupta', type: 'Video Session', date: 'Feb 26', initials: 'SG', amount: 1200, avatarColor: _orange),
  _Transaction(clientName: 'Karan Verma', type: 'Chat Session', date: 'Feb 25', initials: 'KV', amount: 800, avatarColor: _blue),
];

// Last 6 months bar chart data (relative heights 0–1)
const _barData = [
  ('Sep', 0.45), ('Oct', 0.60), ('Nov', 0.55),
  ('Dec', 0.80), ('Jan', 0.70), ('Feb', 1.0),
];

class ProviderEarningsScreen extends StatefulWidget {
  final String role;
  const ProviderEarningsScreen({super.key, required this.role});

  @override
  State<ProviderEarningsScreen> createState() => _ProviderEarningsScreenState();
}

class _ProviderEarningsScreenState extends State<ProviderEarningsScreen> {
  String _period = 'This Month';
  final _periods = ['This Week', 'This Month', 'This Year'];

  Color get _accent => widget.role == 'buddy' ? _green : _orange;

  @override
  Widget build(BuildContext context) {
    final accent = _accent;
    return Scaffold(
      backgroundColor: _bg,
      body: CustomScrollView(
        slivers: [
          _buildHeader(context, accent),
          SliverToBoxAdapter(child: _buildEarningsCard(accent)),
          SliverToBoxAdapter(child: _buildBarChart(accent)),
          SliverToBoxAdapter(child: _buildPayoutButton(accent)),
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            child: Text('Recent Transactions', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
          )),
          SliverList(delegate: SliverChildBuilderDelegate((_, i) => _txCard(_transactions[i]), childCount: _transactions.length)),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext ctx, Color accent) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: accent,
      automaticallyImplyLeading: false,
      title: Text('Earnings', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: PopupMenuButton<String>(
            initialValue: _period,
            onSelected: (v) => setState(() => _period = v),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            color: Colors.white,
            elevation: 8,
            offset: const Offset(0, 44),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(_period, style: GoogleFonts.inter(fontSize: 12.5, color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(width: 4),
                const Icon(Icons.expand_more_rounded, color: Colors.white, size: 16),
              ]),
            ),
            itemBuilder: (_) => _periods.map((p) => PopupMenuItem(
              value: p,
              child: Row(children: [
                Icon(p == _period ? Icons.radio_button_checked : Icons.radio_button_unchecked, size: 16, color: accent),
                const SizedBox(width: 10),
                Text(p, style: GoogleFonts.inter(fontSize: 13, fontWeight: p == _period ? FontWeight.w700 : FontWeight.w500, color: _textDark)),
              ]),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildEarningsCard(Color accent) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.75)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Total Earnings · $_period', style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 8),
        Text('₹48,200', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _miniStat('Sessions', '32', Icons.event_outlined)),
          Container(width: 1, height: 36, color: Colors.white30),
          Expanded(child: _miniStat('Avg/Session', '₹1,506', Icons.calculate_outlined)),
          Container(width: 1, height: 36, color: Colors.white30),
          Expanded(child: _miniStat('Pending', '₹6,400', Icons.pending_outlined)),
        ]),
      ]),
    );
  }

  Widget _miniStat(String label, String value, IconData icon) {
    return Column(children: [
      Icon(icon, color: Colors.white70, size: 16),
      const SizedBox(height: 4),
      Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
      Text(label, style: GoogleFonts.inter(fontSize: 9.5, color: Colors.white60)),
    ]);
  }

  Widget _buildBarChart(Color accent) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('6-Month Trend', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
        const SizedBox(height: 16),
        SizedBox(
          height: 110,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _barData.map((b) {
              final isLast = b.$1 == 'Feb';
              return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Container(
                  width: 30,
                  height: 72 * b.$2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: isLast ? [accent, accent.withValues(alpha: 0.7)] : [const Color(0xFFEEEEEE), const Color(0xFFE0E0E0)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                ),
                const SizedBox(height: 6),
                Text(b.$1, style: GoogleFonts.inter(fontSize: 10, fontWeight: isLast ? FontWeight.bold : FontWeight.normal, color: isLast ? accent : _textMid)),
              ]);
            }).toList(),
          ),
        ),
      ]),
    );
  }

  Widget _buildPayoutButton(Color accent) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))]),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.account_balance_rounded, color: _green, size: 24)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Available for Payout', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
          Text('₹41,800 · HDFC Bank ending 4521', style: GoogleFonts.inter(fontSize: 11.5, color: _textMid)),
        ])),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(backgroundColor: _green, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
          child: Text('Withdraw', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ]),
    );
  }

  Widget _txCard(_Transaction t) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Row(children: [
        CircleAvatar(radius: 20, backgroundColor: t.avatarColor.withValues(alpha: 0.15), child: Text(t.initials, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: t.avatarColor))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.clientName, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
          const SizedBox(height: 2),
          Text('${t.type} · ${t.date}', style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
        ])),
        Text('+₹${t.amount.toInt()}', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _green)),
      ]),
    );
  }
}
