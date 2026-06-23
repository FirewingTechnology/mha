import 'package:flutter/material.dart';
import '../config/theme_config.dart';
import '../models/user_model.dart';

class DoctorCard extends StatelessWidget {
  final dynamic professional; // Can be Doctor or Psychiatrist
  final VoidCallback? onTap;
  final VoidCallback? onBookTap;

  const DoctorCard({
    super.key,
    required this.professional,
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
    professional: Doctor(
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

  // Helper methods to extract common properties
  String _getName() {
    if (professional is Psychiatrist) {
      final psych = professional as Psychiatrist;
      return psych.user?.fullName ?? 'Dr. Unknown';
    } else if (professional is Doctor) {
      final doc = professional as Doctor;
      return doc.user?.fullName ?? 'Dr. Unknown';
    } else if (professional is Counselor) {
      final couns = professional as Counselor;
      return couns.user?.fullName ?? 'Counselor Unknown';
    }
    return 'Professional';
  }

  String? _getProfileImage() {
    if (professional is Psychiatrist) {
      final psych = professional as Psychiatrist;
      return psych.profileImage ?? psych.user?.profilePicture;
    } else if (professional is Doctor) {
      final doc = professional as Doctor;
      return doc.user?.profilePicture;
    } else if (professional is Counselor) {
      final couns = professional as Counselor;
      return couns.user?.profilePicture;
    }
    return null;
  }

  String _getSpecialization() {
    if (professional is Psychiatrist) {
      final psych = professional as Psychiatrist;
      return psych.specialization ?? 'Psychiatrist';
    } else if (professional is Doctor) {
      final doc = professional as Doctor;
      return doc.specialization ?? 'Doctor';
    } else if (professional is Counselor) {
      final couns = professional as Counselor;
      return couns.specialization ?? 'Counselor';
    }
    return 'Medical Professional';
  }

  double _getRating() {
    if (professional is Psychiatrist) {
      final psych = professional as Psychiatrist;
      return psych.rating ?? 0.0;
    } else if (professional is Doctor) {
      final doc = professional as Doctor;
      return doc.rating ?? 0.0;
    } else if (professional is Counselor) {
      final couns = professional as Counselor;
      return couns.rating ?? 0.0;
    }
    return 0.0;
  }

  int _getReviews() {
    if (professional is Psychiatrist) {
      final psych = professional as Psychiatrist;
      return psych.reviewCount ?? 0;
    } else if (professional is Doctor) {
      final doc = professional as Doctor;
      return doc.totalReviews ?? 0;
    } else if (professional is Counselor) {
      final couns = professional as Counselor;
      return couns.totalReviews ?? 0;
    }
    return 0;
  }

  double _getFee() {
    if (professional is Psychiatrist) {
      final psych = professional as Psychiatrist;
      return psych.consultationFee ?? 500.0;
    } else if (professional is Doctor) {
      final doc = professional as Doctor;
      return doc.consultationFee ?? 500.0;
    } else if (professional is Counselor) {
      final couns = professional as Counselor;
      return couns.consultationFee ?? 500.0;
    }
    return 500.0;
  }

  int _getExperience() {
    if (professional is Psychiatrist) {
      final psych = professional as Psychiatrist;
      return psych.experience ?? 0;
    } else if (professional is Doctor) {
      final doc = professional as Doctor;
      return doc.experience ?? 0;
    } else if (professional is Counselor) {
      final couns = professional as Counselor;
      return couns.yearsOfExperience ?? 0;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final docName = _getName();
    final profileImage = _getProfileImage();
    final specialization = _getSpecialization();
    final rating = _getRating();
    final reviews = _getReviews();
    final fee = _getFee();
    final experience = _getExperience();
    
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
