import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class DoctorReviewsScreen extends StatefulWidget {
  const DoctorReviewsScreen({super.key});

  @override
  State<DoctorReviewsScreen> createState() => _DoctorReviewsScreenState();
}

class _DoctorReviewsScreenState extends State<DoctorReviewsScreen> {
  final List<Review> reviews = [
    Review(
      id: 1,
      patientName: 'John Doe',
      rating: 5,
      date: DateTime.now().subtract(const Duration(days: 5)),
      comment:
          'Excellent consultation. Dr. Smith was very helpful and understanding.',
      verified: true,
    ),
    Review(
      id: 2,
      patientName: 'Jane Smith',
      rating: 4,
      date: DateTime.now().subtract(const Duration(days: 15)),
      comment: 'Great doctor, very professional. Highly recommended.',
      verified: true,
    ),
    Review(
      id: 3,
      patientName: 'Mike Johnson',
      rating: 5,
      date: DateTime.now().subtract(const Duration(days: 30)),
      comment: 'Best mental health doctor I have seen. Very compassionate.',
      verified: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final double avgRating =
        reviews.isEmpty ? 0 : reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reviews'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rating Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Overall Rating',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          avgRating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          children: [
                            Row(
                              children: List.generate(
                                5,
                                (index) => Icon(
                                  index < avgRating ? Icons.star : Icons.star_border,
                                  color: Colors.orange,
                                  size: 16,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${reviews.length} Reviews',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Recent Reviews',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...reviews.map((review) => _buildReviewCard(review)),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(Review review) {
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.patientName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (review.verified)
                      Row(
                        children: const [
                          Icon(Icons.verified, size: 12, color: Colors.blue),
                          SizedBox(width: 4),
                          Text(
                            'Verified Patient',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      index < review.rating ? Icons.star : Icons.star_border,
                      color: Colors.orange,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              review.comment,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${review.date.day}/${review.date.month}/${review.date.year}',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Review {
  final int id;
  final String patientName;
  final int rating;
  final DateTime date;
  final String comment;
  final bool verified;

  Review({
    required this.id,
    required this.patientName,
    required this.rating,
    required this.date,
    required this.comment,
    required this.verified,
  });
}
