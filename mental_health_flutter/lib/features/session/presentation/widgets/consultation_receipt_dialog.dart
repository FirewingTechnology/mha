import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/consultation_models.dart';

class ConsultationReceiptDialog extends StatelessWidget {
  final ConsultationReceiptModel receipt;
  final VoidCallback onClose;

  const ConsultationReceiptDialog({
    super.key,
    required this.receipt,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final modeStr = receipt.mode == ConsultationMode.voice
        ? 'Voice Call'
        : (receipt.mode == ConsultationMode.video ? 'Video Call' : 'Chat Consultation');

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon Badge
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle_rounded, color: Colors.green.shade600, size: 36),
              ),
              const SizedBox(height: 14),

              Text(
                "Consultation Summary",
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "$modeStr with ${receipt.expertName}",
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 18),

              // Total Gross Amount Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF7ED), Color(0xFFFEF3C7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Column(
                  children: [
                    Text(
                      "TOTAL DEDUCTED",
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF9A3412),
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "₹${receipt.grossAmount.toStringAsFixed(2)}",
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF9A3412),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified_rounded, size: 12, color: Colors.green.shade800),
                          const SizedBox(width: 4),
                          Text(
                            "Ledger Status: ${receipt.reconciliationStatus}",
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Itemized Breakdown Table
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    _buildReceiptRow("Billable Duration", "${receipt.durationMinutes} min${receipt.durationMinutes == 1 ? '' : 's'}"),
                    const Divider(height: 16, color: Color(0xFFE2E8F0)),
                    _buildReceiptRow("Consultation Rate", "₹${receipt.ratePerMinute.toStringAsFixed(0)} / min"),
                    const Divider(height: 16, color: Color(0xFFE2E8F0)),
                    _buildReceiptRow("Professional Payout (85%)", "₹${receipt.professionalAmount.toStringAsFixed(2)}"),
                    const Divider(height: 16, color: Color(0xFFE2E8F0)),
                    _buildReceiptRow("Platform Fee (15%)", "₹${receipt.platformCommission.toStringAsFixed(2)}"),
                    if (receipt.newBalance != null) ...[
                      const Divider(height: 16, color: Color(0xFFE2E8F0)),
                      _buildReceiptRow("Wallet Balance", "₹${receipt.newBalance!.toStringAsFixed(2)}", isHighlighted: true),
                    ],
                    if (receipt.transactionId != null) ...[
                      const Divider(height: 16, color: Color(0xFFE2E8F0)),
                      _buildReceiptRow("Transaction ID", receipt.transactionId!, isMono: true),
                    ],
                    if (receipt.terminationReason != null) ...[
                      const Divider(height: 16, color: Color(0xFFE2E8F0)),
                      _buildReceiptRow("End Reason", receipt.terminationReason!),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Done Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onClose,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    "Back to Home",
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isHighlighted = false, bool isMono = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12.5,
            color: const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
            color: isHighlighted ? Colors.green.shade700 : const Color(0xFF1E293B),
            letterSpacing: isMono ? 0.3 : 0,
          ),
        ),
      ],
    );
  }
}
