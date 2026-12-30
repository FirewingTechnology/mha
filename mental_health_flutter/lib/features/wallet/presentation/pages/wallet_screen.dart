import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/wallet_controller.dart';
import 'package:mental_health_flutter/features/payments/presentation/controllers/payments_controller.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:intl/intl.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(walletControllerProvider.notifier).fetchAll());
  }

  @override
  Widget build(BuildContext context) {
    final walletState = ref.watch(walletControllerProvider);
    final paymentsState = ref.watch(paymentsControllerProvider);

    // Listen to payment errors to show snackbar
    ref.listen<PaymentsState>(paymentsControllerProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!), backgroundColor: AppTheme.errorColor),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Wallet', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 22)),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.read(walletControllerProvider.notifier).fetchAll(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (walletState.isLoading && !walletState.isLoaded)
                _buildLoadingCard()
              else if (walletState.errorMessage != null && !walletState.isLoaded)
                _buildErrorCard(walletState.errorMessage!)
              else
                _buildBalanceCard(walletState, paymentsState),
              const SizedBox(height: 24),
              Text('Recent Transactions', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              const SizedBox(height: 16),
              if (walletState.isLoading && walletState.transactions.isEmpty && !walletState.isLoaded)
                const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator()))
              else if (walletState.transactions.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long_outlined, size: 48, color: AppTheme.textSecondary),
                        const SizedBox(height: 16),
                        Text('No transactions', style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('Your wallet transactions will appear here.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: walletState.transactions.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final tx = walletState.transactions[index];
                    final typeStr = tx.type.toLowerCase();
                    final isCredit = typeStr == 'credit' || typeStr == 'topup' || typeStr == 'promotional_credit';
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: isCredit ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                        child: Icon(
                          isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isCredit ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(tx.reason, style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                      subtitle: Text(DateFormat('MMM dd, yyyy - hh:mm a').format(tx.timestamp), style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      trailing: Text(
                        '${isCredit ? '+' : '-'} ₹${tx.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: isCredit ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Available Balance', style: GoogleFonts.inter(fontSize: 14, color: Colors.white70)),
          const SizedBox(height: 12),
          const SizedBox(
            height: 44,
            child: Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                ),
                SizedBox(width: 12),
                Text('Loading balance...', style: TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.errorColor.withValues(alpha: 0.3)),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline_rounded, color: AppTheme.errorColor, size: 24),
              const SizedBox(width: 8),
              Text('Wallet unavailable', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Unable to load wallet. Please try again.',
            style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref.read(walletControllerProvider.notifier).fetchAll(),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(WalletState walletState, PaymentsState paymentsState) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Available Balance', style: GoogleFonts.inter(fontSize: 14, color: Colors.white70)),
          const SizedBox(height: 8),
          Text('₹${walletState.balance.toStringAsFixed(2)}', style: GoogleFonts.inter(fontSize: 44, fontWeight: FontWeight.bold, color: Colors.white, height: 1)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: paymentsState.isProcessing
                  ? null
                  : () => _showTopUpSheet(context),
              icon: paymentsState.isProcessing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppTheme.primaryColor, strokeWidth: 2))
                  : const Icon(Icons.add_rounded, color: AppTheme.primaryColor),
              label: Text(paymentsState.isProcessing ? 'Processing...' : 'Add Money', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          )
        ],
      ),
    );
  }

  void _showTopUpSheet(BuildContext context) {
    final amounts = [100.0, 250.0, 500.0, 1000.0];
    double selectedAmount = 250.0;
    final customCtrl = TextEditingController(text: "250");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Add Money to Wallet", style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close_rounded)),
                ],
              ),
              const SizedBox(height: 16),
              Text("Select Recharge Amount", style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: amounts.map((amt) {
                  final isSel = selectedAmount == amt;
                  return InkWell(
                    onTap: () {
                      setModalState(() {
                        selectedAmount = amt;
                        customCtrl.text = amt.toStringAsFixed(0);
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSel ? AppTheme.primaryColor : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "₹${amt.toStringAsFixed(0)}",
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          color: isSel ? Colors.white : const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: customCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixText: "₹ ",
                  labelText: "Custom Amount",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (val) {
                  final parsed = double.tryParse(val);
                  if (parsed != null) {
                    setModalState(() => selectedAmount = parsed);
                  }
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: ref.read(paymentsControllerProvider).isProcessing || selectedAmount <= 0
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          ref.read(paymentsControllerProvider.notifier).initiateTopup(selectedAmount);
                        },
                  child: Text("Proceed to Pay ₹${selectedAmount.toStringAsFixed(0)}", style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(customCtrl.dispose);
  }
}
