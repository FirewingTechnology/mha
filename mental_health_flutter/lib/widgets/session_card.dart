import 'package:flutter/material.dart';
import '../config/theme_config.dart';
import 'custom_card.dart';

class SessionSummaryCard extends StatelessWidget {
  final String summary;
  final List<AssessmentScore>? scores;
  final List<String>? activities;
  final List<String>? medications;

  const SessionSummaryCard({
    super.key,
    required this.summary,
    this.scores,
    this.activities,
    this.medications,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Session Summary
          CardWithHeader(
            headerText: 'Session Summary',
            headerIcon: const Icon(Icons.description, color: Colors.white),
            child: Text(
              summary,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: ThemeConfig.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Assessment Scores
          if (scores != null && scores!.isNotEmpty)
            CardWithHeader(
              headerText: 'Assessment Scores',
              headerIcon: const Icon(Icons.assessment, color: Colors.white),
              child: Column(
                children: scores!
                    .map((score) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                score.label,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getScoreColor(score.severity),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  score.severity,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
          const SizedBox(height: 12),
          // Recommended Activities
          if (activities != null && activities!.isNotEmpty)
            CardWithHeader(
              headerText: 'Recommended Activities',
              headerIcon: const Icon(Icons.task_alt, color: Colors.white),
              child: Column(
                children: activities!
                    .asMap()
                    .entries
                    .map((entry) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${entry.key + 1}.',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
          const SizedBox(height: 12),
          // Medications
          if (medications != null && medications!.isNotEmpty)
            CardWithHeader(
              headerText: 'Medications',
              headerIcon: const Icon(Icons.local_pharmacy, color: Colors.white),
              child: Column(
                children: medications!
                    .asMap()
                    .entries
                    .map((entry) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${entry.key + 1}.',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Color _getScoreColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'mild':
        return ThemeConfig.successColor;
      case 'moderate':
        return ThemeConfig.warningColor;
      case 'severe':
        return ThemeConfig.errorColor;
      default:
        return ThemeConfig.infoColor;
    }
  }
}

class AssessmentScore {
  final String label;
  final String severity;

  AssessmentScore({
    required this.label,
    required this.severity,
  });
}
