import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CrisisSafetyDialog extends StatelessWidget {
  final List<String> detectedTriggers;

  const CrisisSafetyDialog({
    super.key,
    this.detectedTriggers = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shield_outlined, color: Colors.red, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              'You Are Safe & Not Alone',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1A2340),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'We noticed you might be experiencing overwhelming distress or severe pain right now. Free 24/7 confidential help is available immediately.',
              style: GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade700, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _buildHelplineTile(
              context,
              name: 'Tele-MANAS (Govt of India)',
              number: '14416',
              subtitle: 'Toll-Free 24/7 National Helpline',
            ),
            const SizedBox(height: 10),
            _buildHelplineTile(
              context,
              name: 'KIRAN Helpline',
              number: '1800-599-0019',
              subtitle: 'Mental Health Rehabilitation 24/7',
            ),
            const SizedBox(height: 10),
            _buildHelplineTile(
              context,
              name: 'Vandrevala Foundation',
              number: '9999 666 555',
              subtitle: '24/7 Crisis Intervention',
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'I Am Safe Now',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelplineTile(BuildContext context, {required String name, required String number, required String subtitle}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.shade50.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF1A2340))),
                Text(subtitle, style: GoogleFonts.inter(fontSize: 10, color: Colors.grey.shade600)),
              ],
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Dialing $name ($number)...')),
              );
            },
            icon: const Icon(Icons.phone, size: 14, color: Colors.white),
            label: Text(number, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
