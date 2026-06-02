import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

class PsychiatristRatingScreen extends StatefulWidget {
  const PsychiatristRatingScreen({Key? key}) : super(key: key);

  @override
  State<PsychiatristRatingScreen> createState() => _PsychiatristRatingScreenState();
}

class _PsychiatristRatingScreenState extends State<PsychiatristRatingScreen> {
  final Logger _logger = Logger();

  // Mock psychiatrist data
  final List<PsychiatristWithRating> psychiatrists = [
    PsychiatristWithRating(
      id: '1',
      name: 'Dr. Sarah Johnson',
      specialty: 'Depression & Anxiety',
      rating: 4.8,
      totalReviews: 245,
      profileImage: 'assets/images/psychiatrist1.png',
      description: 'Specializes in cognitive behavioral therapy',
      isRated: true,
      userRating: 5,
      userReview: 'Excellent psychiatrist! Very compassionate and helpful.',
    ),
    PsychiatristWithRating(
      id: '2',
      name: 'Dr. Michael Chen',
      specialty: 'PTSD & Trauma',
      rating: 4.6,
      totalReviews: 182,
      profileImage: 'assets/images/psychiatrist2.png',
      description: 'Expert in trauma-focused therapy',
      isRated: false,
    ),
    PsychiatristWithRating(
      id: '3',
      name: 'Dr. Emily Watson',
      specialty: 'Bipolar Disorder',
      rating: 4.7,
      totalReviews: 198,
      profileImage: 'assets/images/psychiatrist3.png',
      description: 'Specialized in mood disorder management',
      isRated: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Rate Your Psychiatrist',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(20),
        itemCount: psychiatrists.length,
        itemBuilder: (context, index) {
          return _buildPsychiatristCard(psychiatrists[index], index);
        },
      ),
    );
  }

  Widget _buildPsychiatristCard(PsychiatristWithRating psychiatrist, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      child: Column(
        children: [
          // Psychiatrist info header
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile image
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[300],
                  ),
                  child: Icon(Icons.person, size: 40, color: Colors.grey[600]),
                ),
                SizedBox(width: 16),
                // Psychiatrist details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        psychiatrist.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        psychiatrist.specialty,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Row(
                            children: [
                              Icon(Icons.star, size: 16, color: Colors.amber),
                              SizedBox(width: 4),
                              Text(
                                psychiatrist.rating.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 4),
                              Text(
                                '(${psychiatrist.totalReviews} reviews)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 0),
          // Rating section
          Padding(
            padding: EdgeInsets.all(16),
            child: psychiatrist.isRated
                ? _buildRatedView(psychiatrist)
                : _buildRatingView(psychiatrist),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingView(PsychiatristWithRating psychiatrist) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Share your experience',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 12),
        // Star rating
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      psychiatrist.userRating = index + 1;
                    });
                  },
                  child: Icon(
                    Icons.star,
                    size: 36,
                    color: (psychiatrist.userRating ?? 0) > index
                        ? Colors.amber
                        : Colors.grey[300],
                  ),
                ),
              );
            }),
          ),
        ),
        SizedBox(height: 16),
        // Review text field
        TextField(
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Share your experience with this psychiatrist...',
            hintStyle: TextStyle(color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: EdgeInsets.all(12),
          ),
          onChanged: (value) {
            psychiatrist.userReview = value;
          },
        ),
        SizedBox(height: 12),
        // Submit button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              _submitRating(psychiatrist);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Submit Rating',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRatedView(PsychiatristWithRating psychiatrist) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Star display
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    Icons.star,
                    size: 28,
                    color: index < (psychiatrist.userRating ?? 0)
                        ? Colors.amber
                        : Colors.grey[300],
                  );
                }),
              ),
              SizedBox(width: 12),
              Text(
                '${psychiatrist.userRating}/5',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        // Review text
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            psychiatrist.userReview ?? '',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[800],
              height: 1.5,
            ),
          ),
        ),
        SizedBox(height: 12),
        // Edit button
        Center(
          child: TextButton(
            onPressed: () {
              setState(() {
                psychiatrist.isRated = false;
              });
            },
            child: Text(
              'Edit Rating',
              style: TextStyle(color: Colors.blue),
            ),
          ),
        ),
      ],
    );
  }

  void _submitRating(PsychiatristWithRating psychiatrist) {
    if ((psychiatrist.userRating ?? 0) == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a rating'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      psychiatrist.isRated = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Rating submitted successfully'),
        backgroundColor: Colors.green,
      ),
    );

    _logger.i('Rating submitted for ${psychiatrist.name}');
  }
}

class PsychiatristWithRating {
  final String id;
  final String name;
  final String specialty;
  final double rating;
  final int totalReviews;
  final String profileImage;
  final String description;
  bool isRated;
  int? userRating;
  String? userReview;

  PsychiatristWithRating({
    required this.id,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.totalReviews,
    required this.profileImage,
    required this.description,
    this.isRated = false,
    this.userRating,
    this.userReview,
  });
}
