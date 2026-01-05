import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class AssessmentsScreen extends StatefulWidget {
  const AssessmentsScreen({super.key});

  @override
  State<AssessmentsScreen> createState() => _AssessmentsScreenState();
}

class _AssessmentsScreenState extends State<AssessmentsScreen> {
  final List<Assessment> assessments = [
    Assessment(
      id: 'ASMT001',
      title: 'PHQ-9 Depression Scale',
      description: 'Assess your depression level',
      category: 'Mental Health',
      duration: '5 min',
      date: DateTime.now().subtract(const Duration(days: 7)),
      score: 12,
      maxScore: 27,
      status: 'Completed',
    ),
    Assessment(
      id: 'ASMT002',
      title: 'GAD-7 Anxiety Scale',
      description: 'Measure your anxiety levels',
      category: 'Mental Health',
      duration: '5 min',
      date: DateTime.now().subtract(const Duration(days: 14)),
      score: 15,
      maxScore: 21,
      status: 'Completed',
    ),
    Assessment(
      id: 'ASMT003',
      title: 'Sleep Quality Assessment',
      description: 'Evaluate your sleep patterns',
      category: 'Sleep',
      duration: '8 min',
      date: DateTime.now().subtract(const Duration(days: 21)),
      score: 18,
      maxScore: 25,
      status: 'Completed',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessments'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Health Assessments',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...assessments.map((assessment) => _buildAssessmentCard(assessment)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: const Text('Take New Assessment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ThemeConfig.secondaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssessmentCard(Assessment assessment) {
    final percentage = (assessment.score / assessment.maxScore) * 100;
    final severity = _getSeverity(percentage);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assessment.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        assessment.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getSeverityColor(severity),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    severity,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  assessment.category,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  assessment.duration,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Score Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Score',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${assessment.score}/${assessment.maxScore}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percentage / 100,
                    minHeight: 6,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getSeverityColor(severity),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Completed: ${assessment.date.day}/${assessment.date.month}/${assessment.date.year}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeConfig.infoColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  ),
                  child: const Text(
                    'View Report',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getSeverity(double percentage) {
    if (percentage < 25) return 'Minimal';
    if (percentage < 50) return 'Mild';
    if (percentage < 75) return 'Moderate';
    return 'Severe';
  }

  Color _getSeverityColor(String severity) {
    switch (severity) {
      case 'Minimal':
        return Colors.green;
      case 'Mild':
        return Colors.yellow.shade700;
      case 'Moderate':
        return Colors.orange;
      case 'Severe':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class Assessment {
  final String id;
  final String title;
  final String description;
  final String category;
  final String duration;
  final DateTime date;
  final int score;
  final int maxScore;
  final String status;

  Assessment({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.duration,
    required this.date,
    required this.score,
    required this.maxScore,
    required this.status,
  });
}
