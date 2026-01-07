import 'package:flutter/material.dart';
import '../config/theme_config.dart';
import '../models/user_model.dart';

class DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final VoidCallback? onTap;
  final VoidCallback? onBookTap;

  const DoctorCard({
    super.key,
    required this.doctor,
    this.onTap,
    this.onBookTap,
  });
  
  // Compatibility constructor for legacy usage
  DoctorCard.legacy({
    Key? key,
    required String name,
    String? profileImage,
    required String specialization,
    double rating = 0.0,
    int reviews = 0,
    required double fee,
    VoidCallback? onTap,
    VoidCallback? onBookTap,
  }) : this(
    key: key,
    doctor: Doctor(
      userId: '',
      user: User(
        email: '',
        fullName: name,
        role: 'doctor',
        profilePicture: profileImage,
      ),
      specialization: specialization,
      rating: rating,
      totalReviews: reviews,
      consultationFee: fee,
    ),
    onTap: onTap,
    onBookTap: onBookTap,
  );

  @override
  Widget build(BuildContext context) {
    final docName = doctor.user?.fullName ?? 'Dr. Unknown';
    final profileImage = doctor.user?.profilePicture;
    final specialization = doctor.specialization ?? 'General Practice';
    final rating = doctor.rating ?? 0.0;
    final reviews = doctor.totalReviews ?? 0;
    final fee = doctor.consultationFee ?? 0.0;
    final experience = doctor.yearsOfExperience ?? 0;
    
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                image: profileImage != null
                    ? DecorationImage(
                        image: NetworkImage(profileImage),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: Colors.grey[200],
              ),
              child: profileImage == null
                  ? const Icon(Icons.person, size: 60, color: Colors.grey)
                  : null,
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      docName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      specialization,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Experience
                    if (experience > 0)
                      Text(
                        '$experience years experience',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    const SizedBox(height: 8),
                    // Rating
                    if (rating > 0)
                      Row(
                        children: [
                          const Icon(Icons.star,
                              size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            '$rating ($reviews reviews)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    const Spacer(),
                    // Fee and Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₹${fee.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: ThemeConfig.secondaryColor,
                          ),
                        ),
                        ElevatedButton(
                          onPressed: onBookTap,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ThemeConfig.secondaryColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: const Text(
                            'Book',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
