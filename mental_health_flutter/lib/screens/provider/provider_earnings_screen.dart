import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/network/api_client.dart';
import '../../core/socket/socket_manager.dart';

const _orange = Color(0xFFFF6B35);
const _green = Color(0xFF27AE60);
const _bg = Color(0xFFF7F8FC);
const _textDark = Color(0xFF1A2340);
const _textMid = Color(0xFF5A6B7A);

class _TransactionItem {
  final String id;
  final String clientName;
  final String type;
  final String date;
  final String initials;
  final double amount;
  final bool isCredit;

  const _TransactionItem({
    required this.id,
    required this.clientName,
    required this.type,
    required this.date,
    required this.initials,
    required this.amount,
    this.isCredit = true,
  });

  factory _TransactionItem.fromJson(Map<String, dynamic> json) {
    final isCredit = (json['type'] ?? '').toString().toLowerCase() != 'debit';
    final rawName = (json['clientName'] ?? json['reason'] ?? (isCredit ? 'Consultation Earning' : 'Payout')).toString();
    final words = rawName.trim().split(' ');
    final initials = words.isNotEmpty
        ? (words[0].isNotEmpty ? words[0][0] : '') + (words.length > 1 && words[1].isNotEmpty ? words[1][0] : '')
        : 'CL';

    return _TransactionItem(
      id: (json['id'] ?? json['transactionId'] ?? '').toString(),
      clientName: rawName,
      type: json['reason'] ?? (isCredit ? 'Live Consultation' : 'Withdrawal'),
      date: (json['date'] ?? json['timestamp'] ?? '').toString(),
      initials: initials.toUpperCase(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      isCredit: isCredit,
    );
  }
}

class _BarMonthData {
  final String month;
  final double amount;
  final int sessions;

  const _BarMonthData(this.month, this.amount, this.sessions);
}

class ProviderEarningsScreen extends StatefulWidget {
  final String role;
  const ProviderEarningsScreen({super.key, required this.role});

  @override
  State<ProviderEarningsScreen> createState() => _ProviderEarningsScreenState();
}

class _ProviderEarningsScreenState extends State<ProviderEarningsScreen> {
  String _period = 'This Month';
  final _periods = ['Today', 'This Week', 'This Month', 'This Year', 'Lifetime'];

  bool _isLoading = true;
  String? _errorMessage;

  double _availableBalance = 0.0;
  Map<String, double> _revenue = {
    'today': 0.0,
    'weekly': 0.0,
    'monthly': 0.0,
    'yearly': 0.0,
    'lifetime': 0.0,
  };
  int _totalSessions = 0;
  int _todaySessions = 0;
  double _avgPerSession = 0.0;
  List<_BarMonthData> _monthlyTrend = [];
  List<_TransactionItem> _transactions = [];

  Color get _accent => widget.role == 'buddy' ? _green : _orange;

  @override
  void initState() {
    super.initState();
    _fetchEarningsData();
    _initSocketListener();
  }

  void _initSocketListener() {
    final sm = SocketManager();
    sm.on('professional_wallet_updated', (_) {
      if (mounted) _fetchEarningsData(silent: true);
    });
    sm.on('wallet.updated', (_) {
      if (mounted) _fetchEarningsData(silent: true);
    });
    sm.on('consultation_ended', (_) {
      if (mounted) _fetchEarningsData(silent: true);
    });
  }

  Future<void> _fetchEarningsData({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final dio = ApiClient().dio;
      final res = await dio.get('/expert/analytics/dashboard');

      if (res.statusCode == 200 && res.data is Map && res.data['analytics'] is Map) {
        final analytics = res.data['analytics'] as Map;
        final rev = analytics['revenue'] is Map ? analytics['revenue'] as Map : {};
        final sess = analytics['sessions'] is Map ? analytics['sessions'] as Map : {};

        final todayVal = (rev['today'] as num?)?.toDouble() ?? 0.0;
        final weekVal = (rev['weekly'] as num?)?.toDouble() ?? 0.0;
        final monthVal = (rev['monthly'] as num?)?.toDouble() ?? 0.0;
        final yearVal = (rev['yearly'] as num?)?.toDouble() ?? 0.0;
        final lifeVal = (rev['lifetime'] as num?)?.toDouble() ?? 0.0;

        final totSess = (sess['totalSessions'] as num?)?.toInt() ?? 0;
        final todSess = (sess['todaySessions'] as num?)?.toInt() ?? 0;
        final avgSess = (sess['avgPerSession'] as num?)?.toDouble() ?? 0.0;
        final walletBal = (analytics['availableWalletBalance'] as num?)?.toDouble() ?? 0.0;

        // Parse 6-Month Trend
        List<_BarMonthData> trend = [];
        if (analytics['monthlyTrend'] is List) {
          for (var item in analytics['monthlyTrend']) {
            if (item is Map) {
              trend.add(_BarMonthData(
                (item['month'] ?? '').toString(),
                (item['amount'] as num?)?.toDouble() ?? 0.0,
                (item['sessions'] as num?)?.toInt() ?? 0,
              ));
            }
          }
        }

        // Parse Recent Transactions
        List<_TransactionItem> txList = [];
        if (analytics['recentTransactions'] is List) {
          for (var item in analytics['recentTransactions']) {
            if (item is Map) {
              txList.add(_TransactionItem.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }

        if (mounted) {
          setState(() {
            _isLoading = false;
            _availableBalance = walletBal;
            _revenue = {
              'today': todayVal,
              'weekly': weekVal,
              'monthly': monthVal,
              'yearly': yearVal,
              'lifetime': lifeVal,
            };
            _totalSessions = totSess;
            _todaySessions = todSess;
            _avgPerSession = avgSess;
            _monthlyTrend = trend;
            _transactions = txList;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Could not retrieve earnings data.';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load earnings: $e';
        });
      }
    }
  }

  double get _currentPeriodEarnings {
    switch (_period) {
      case 'Today':
        return _revenue['today'] ?? 0.0;
      case 'This Week':
        return _revenue['weekly'] ?? 0.0;
      case 'This Month':
        return _revenue['monthly'] ?? 0.0;
      case 'This Year':
        return _revenue['yearly'] ?? 0.0;
      case 'Lifetime':
        return _revenue['lifetime'] ?? 0.0;
      default:
        return _revenue['monthly'] ?? 0.0;
    }
  }

  int get _currentPeriodSessions {
    switch (_period) {
      case 'Today':
        return _todaySessions;
      default:
        return _totalSessions;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: _bg,
        body: const Center(
          child: CircularProgressIndicator(color: _orange),
        ),
      );
    }

    if (_errorMessage != null && _transactions.isEmpty && _availableBalance == 0) {
      return Scaffold(
        backgroundColor: _bg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, size: 48, color: Colors.redAccent),
                const SizedBox(height: 12),
                Text(_errorMessage!, style: GoogleFonts.inter(fontSize: 14, color: _textDark), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _fetchEarningsData(),
                  style: ElevatedButton.styleFrom(backgroundColor: accent),
                  child: const Text('Retry', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _bg,
      body: RefreshIndicator(
        onRefresh: () => _fetchEarningsData(silent: true),
        color: accent,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          slivers: [
            _buildHeader(context, accent),
            SliverToBoxAdapter(child: _buildEarningsCard(accent)),
            if (_monthlyTrend.isNotEmpty) SliverToBoxAdapter(child: _buildBarChart(accent)),
            SliverToBoxAdapter(child: _buildPayoutButton(accent)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent Transactions', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
                    if (_transactions.isNotEmpty)
                      Text('${_transactions.length} records', style: GoogleFonts.inter(fontSize: 12, color: _textMid)),
                  ],
                ),
              ),
            ),
            if (_transactions.isEmpty)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 40, color: Colors.grey.shade400),
                      const SizedBox(height: 10),
                      Text('No Consultation Earnings Yet', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: _textDark)),
                      const SizedBox(height: 4),
                      Text('Earnings will appear here automatically when you complete consultations with clients.', style: GoogleFonts.inter(fontSize: 12, color: _textMid), textAlign: TextAlign.center),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _txCard(_transactions[i]),
                  childCount: _transactions.length,
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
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
    final periodEarnings = _currentPeriodEarnings;
    final periodSessions = _currentPeriodSessions;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [accent, accent.withValues(alpha: 0.78)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Total Earnings · $_period', style: GoogleFonts.inter(fontSize: 12, color: Colors.white70)),
        const SizedBox(height: 8),
        Text('₹${periodEarnings.toStringAsFixed(2)}', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _miniStat('Sessions', '$periodSessions', Icons.event_outlined)),
          Container(width: 1, height: 36, color: Colors.white30),
          Expanded(child: _miniStat('Avg/Session', '₹${_avgPerSession.toStringAsFixed(0)}', Icons.calculate_outlined)),
          Container(width: 1, height: 36, color: Colors.white30),
          Expanded(child: _miniStat('Wallet Bal', '₹${_availableBalance.toStringAsFixed(0)}', Icons.account_balance_wallet_outlined)),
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
    double maxAmt = 0.0;
    for (var b in _monthlyTrend) {
      if (b.amount > maxAmt) maxAmt = b.amount;
    }
    if (maxAmt == 0.0) maxAmt = 1.0;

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
            children: _monthlyTrend.map((b) {
              final isLast = b == _monthlyTrend.last;
              final relativeHeight = (b.amount / maxAmt).clamp(0.08, 1.0);

              return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Container(
                  width: 30,
                  height: 72 * relativeHeight,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isLast ? [accent, accent.withValues(alpha: 0.7)] : [const Color(0xFFEEEEEE), const Color(0xFFE0E0E0)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                ),
                const SizedBox(height: 6),
                Text(b.month, style: GoogleFonts.inter(fontSize: 10, fontWeight: isLast ? FontWeight.bold : FontWeight.normal, color: isLast ? accent : _textMid)),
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
          Text('₹${_availableBalance.toStringAsFixed(2)} · Authoritative Balance', style: GoogleFonts.inter(fontSize: 11.5, color: _textMid)),
        ])),
        ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Payout request of ₹${_availableBalance.toStringAsFixed(2)} submitted for processing.'),
                backgroundColor: _green,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: _green, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
          child: Text('Withdraw', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ]),
    );
  }

  Widget _txCard(_TransactionItem t) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Row(children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: t.isCredit ? _green.withValues(alpha: 0.15) : Colors.redAccent.withValues(alpha: 0.15),
          child: Text(t.initials, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: t.isCredit ? _green : Colors.redAccent)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.clientName, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text('${t.type} · ${t.date}', style: GoogleFonts.inter(fontSize: 11, color: _textMid), maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
        Text(
          '${t.isCredit ? '+' : '-'}₹${t.amount.toStringAsFixed(2)}',
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: t.isCredit ? _green : Colors.redAccent),
        ),
      ]),
    );
  }
}
