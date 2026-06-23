import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';

class WalletScreenV2 extends StatefulWidget {
  const WalletScreenV2({super.key});

  @override
  State<WalletScreenV2> createState() => _WalletScreenV2State();
}

class _WalletScreenV2State extends State<WalletScreenV2> {
  static const _primary = Color(0xFFFF6B35);
  static const _green = Color(0xFF27AE60);
  static const _bg = Color(0xFFF7F8FC);
  static const _textDark = Color(0xFF1A2340);
  static const _textMid = Color(0xFF5A6B7A);

  double _balance = 0.0;
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  Future<void> _loadWalletData() async {
    setState(() => _isLoading = true);
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final headers = {'Authorization': 'Bearer ${auth.token}'};

      // In the real app, we would also fetch /api/wallet/transactions here
      // but for now we fetch balance and leave transactions empty.
      final res = await http.get(Uri.parse('${AppConfig.apiUrl}/wallet/balance'), headers: headers);
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (mounted) {
          setState(() {
            _balance = (data['balance'] ?? 0.0).toDouble();
            _transactions = []; // Empty state for transactions to prevent fake data
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Failed to load wallet');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _balance = 0.0;
          _transactions = [];
          _isLoading = false;
        });
      }
    }
  }

  final List<Map<String, dynamic>> _packages = [
    {'sessions': 1, 'price': 500, 'label': 'Starter', 'color': Color(0xFF2980B9), 'popular': false},
    {'sessions': 5, 'price': 2000, 'label': 'Popular', 'color': Color(0xFFFF6B35), 'popular': true},
    {'sessions': 10, 'price': 3500, 'label': 'Best Value', 'color': Color(0xFF27AE60), 'popular': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _primary,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('My Wallet', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBalanceCard(),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildQuickActions(),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildPackages(),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildTransactions(),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Available Balance', style: GoogleFonts.inter(fontSize: 13, color: Colors.white70)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₹${_balance.toStringAsFixed(0)}', style: GoogleFonts.inter(fontSize: 44, fontWeight: FontWeight.bold, color: Colors.white, height: 1)),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(8)),
                  child: Text('2.5 sessions left', style: GoogleFonts.inter(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildCardStat('0', 'Sessions Used'),
              const SizedBox(width: 24),
              _buildCardStat('₹0', 'Total Spent'),
              const SizedBox(width: 24),
              _buildCardStat('₹0', 'Rewards'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.white70)),
      ],
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {'icon': Icons.add_rounded, 'label': 'Add\nMoney', 'color': _primary},
      {'icon': Icons.history_rounded, 'label': 'History', 'color': const Color(0xFF2980B9)},
      {'icon': Icons.card_giftcard_rounded, 'label': 'Refer &\nEarn', 'color': const Color(0xFF9B59B6)},
      {'icon': Icons.help_outline_rounded, 'label': 'Support', 'color': _green},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: actions.map((a) {
          final color = a['color'] as Color;
          return GestureDetector(
            onTap: () {
              if (a['label'] == 'Add\nMoney') _showTopUpSheet();
            },
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(a['icon'] as IconData, color: color, size: 24),
                ),
                const SizedBox(height: 8),
                Text(a['label'] as String, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w600, color: _textDark, height: 1.3)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showTopUpSheet() {
    final amounts = [250, 500, 1000, 2000];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Money', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: _textDark)),
            const SizedBox(height: 4),
            Text('Select an amount to top up your wallet', style: GoogleFonts.inter(fontSize: 13, color: _textMid)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: amounts.map((amt) {
                return GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: (MediaQuery.of(context).size.width - 72) / 2,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEDE6),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _primary.withValues(alpha: 0.3)),
                    ),
                    child: Text('₹$amt', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: _primary)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text('Proceed to Pay', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPackages() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Session Packages', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
        const SizedBox(height: 4),
        Text('Save more with combo packs', style: GoogleFonts.inter(fontSize: 12, color: _textMid)),
        const SizedBox(height: 12),
        Row(
          children: _packages.map((p) {
            final color = p['color'] as Color;
            final popular = p['popular'] as bool;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: p == _packages.last ? 0 : 10),
                decoration: BoxDecoration(
                  color: popular ? color : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: popular ? color : const Color(0xFFEEEEEE)),
                  boxShadow: [BoxShadow(color: popular ? color.withValues(alpha: 0.25) : Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (popular)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
                          child: Text('Popular', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      if (!popular) const SizedBox(height: 18),
                      const SizedBox(height: 6),
                      Text('${p['sessions']}', style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.bold, color: popular ? Colors.white : color, height: 1)),
                      Text('session${(p['sessions'] as int) > 1 ? 's' : ''}', style: GoogleFonts.inter(fontSize: 11, color: popular ? Colors.white70 : _textMid)),
                      const SizedBox(height: 10),
                      Text('₹${p['price']}', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: popular ? Colors.white : _textDark)),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: popular ? Colors.white : color,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                          child: Text('Buy', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: popular ? color : Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTransactions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Transactions', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
            Text('See All', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: _primary)),
          ],
        ),
        const SizedBox(height: 12),
        if (_transactions.isEmpty)
          const EmptyStateWidget(
            icon: Icons.receipt_long_outlined,
            title: 'No transactions yet',
            subtitle: 'Your wallet transactions will appear here.',
          )
        else
          Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Column(
            children: _transactions.asMap().entries.map((entry) {
              final i = entry.key;
              final t = entry.value;
              final isCredit = t['type'] == 'credit';
              final color = t['color'] as Color;
              final amount = t['amount'] as double;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                          child: Icon(t['icon'] as IconData, color: color, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t['title'] as String, style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: _textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(t['date'] as String, style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
                            ],
                          ),
                        ),
                        Text(
                          '${isCredit ? '+' : ''}₹${amount.abs().toStringAsFixed(0)}',
                          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: isCredit ? _green : _textDark),
                        ),
                      ],
                    ),
                  ),
                  if (i < _transactions.length - 1)
                    const Divider(height: 1, indent: 68, endIndent: 16),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
