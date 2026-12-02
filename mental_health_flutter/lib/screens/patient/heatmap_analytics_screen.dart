import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HeatmapAnalyticsScreen extends StatefulWidget {
  const HeatmapAnalyticsScreen({super.key});

  @override
  State<HeatmapAnalyticsScreen> createState() => _HeatmapAnalyticsScreenState();
}

class _HeatmapAnalyticsScreenState extends State<HeatmapAnalyticsScreen> {
  String _selectedMetric = "Mood Calendar";
  final List<String> _metrics = ["Mood Calendar", "Stress Calendar", "Energy Calendar", "Sleep Calendar", "Meditation Calendar"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('365-Day Animated Heatmaps', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
        iconTheme: const IconThemeData(color: Color(0xFF1A2340)),
      ),
      body: Column(
        children: [
          // Metric Selector Chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _metrics.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final m = _metrics[index];
                final isSelected = _selectedMetric == m;
                return ChoiceChip(
                  label: Text(m, style: GoogleFonts.inter(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: isSelected ? Colors.white : const Color(0xFF1A2340))),
                  selected: isSelected,
                  selectedColor: const Color(0xFFFF6B35),
                  backgroundColor: Colors.white,
                  onSelected: (val) => setState(() => _selectedMetric = m),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 15, offset: const Offset(0, 5))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_selectedMetric, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1A2340))),
                            Text('2026 Overview', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Simulated 365-Day Grid (12 Columns x 7 Rows)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 16,
                            crossAxisSpacing: 4,
                            mainAxisSpacing: 4,
                          ),
                          itemCount: 112,
                          itemBuilder: (context, index) {
                            final int val = (index * 7 + 3) % 4;
                            final Color color = val == 3
                                ? const Color(0xFF27AE60)
                                : (val == 2
                                    ? const Color(0xFFFF6B35)
                                    : (val == 1 ? const Color(0xFF9B59B6) : Colors.grey.shade200));
                            return Container(
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('Less', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
                            const SizedBox(width: 4),
                            _buildLegendBox(Colors.grey.shade200),
                            _buildLegendBox(const Color(0xFF9B59B6)),
                            _buildLegendBox(const Color(0xFFFF6B35)),
                            _buildLegendBox(const Color(0xFF27AE60)),
                            const SizedBox(width: 4),
                            Text('More (High Calm)', style: GoogleFonts.inter(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendBox(Color c) {
    return Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
    );
  }
}
