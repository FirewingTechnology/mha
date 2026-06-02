class Professional {
  final String? id;
  final String name;
  final String email;
  final String role; // psychiatrist, mentor, business_coach, buddy
  final String? profileImage;
  final String? specialization;
  final int? experience;
  final double? consultationFee;
  final double? rating;
  final int? reviewCount;
  final String? availability; // online, offline, emergency
  final List<String>? problemTypes;
  final String? bio;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Professional({
    this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profileImage,
    this.specialization,
    this.experience,
    this.consultationFee,
    this.rating,
    this.reviewCount,
    this.availability,
    this.problemTypes,
    this.bio,
    this.createdAt,
    this.updatedAt,
  });

  factory Professional.fromJson(Map<String, dynamic> json) {
    return Professional(
      id: json['id']?.toString() ?? json['_id']?.toString(),
      name: json['firstName'] != null 
          ? '${json['firstName']} ${json['lastName'] ?? ''}'.trim()
          : json['name'] ?? 'Unknown',
      email: json['email'] ?? '',
      role: json['role'] ?? 'unknown',
      profileImage: json['profilePhoto'] ?? json['profileImage'] ?? json['profile_image'],
      specialization: json['specialization'] ?? '',
      experience: json['experienceYears'] ?? json['experience_years'] ?? 0,
      consultationFee: (json['consultationFee'] ?? json['consultation_fee'])?.toDouble() ?? 500.0,
      rating: (json['rating'])?.toDouble() ?? 0.0,
      reviewCount: json['reviewCount'] ?? json['review_count'] ?? 0,
      availability: json['availability'] ?? 'offline',
      problemTypes: json['problemTypes'] != null 
          ? List<String>.from(json['problemTypes'])
          : null,
      bio: json['shortBio'] ?? json['bio'],
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'role': role,
      if (profileImage != null) 'profileImage': profileImage,
      if (specialization != null) 'specialization': specialization,
      if (experience != null) 'experience': experience,
      if (consultationFee != null) 'consultationFee': consultationFee,
      if (rating != null) 'rating': rating,
      if (reviewCount != null) 'reviewCount': reviewCount,
      if (availability != null) 'availability': availability,
      if (problemTypes != null) 'problemTypes': problemTypes,
      if (bio != null) 'bio': bio,
    };
  }

  // Get status label
  String getStatusLabel() {
    switch (availability) {
      case 'available':
        return 'Online';
      case 'emergency':
        return 'Emergency';
      case 'offline':
      default:
        return 'Offline';
    }
  }

  // Get role label
  String getRoleLabel() {
    switch (role) {
      case 'psychiatrist':
        return 'Psychiatrist';
      case 'mentor':
        return 'Mentor';
      case 'business_coach':
        return 'Business Coach';
      case 'buddy':
        return 'Buddy';
      default:
        return 'Professional';
    }
  }
}

class Mentor extends Professional {
  Mentor({
    String? id,
    required String name,
    required String email,
    String? profileImage,
    String? specialization,
    int? experience,
    double? consultationFee,
    double? rating,
    int? reviewCount,
    String? availability,
    List<String>? problemTypes,
    String? bio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
    id: id,
    name: name,
    email: email,
    role: 'mentor',
    profileImage: profileImage,
    specialization: specialization,
    experience: experience,
    consultationFee: consultationFee ?? 500,
    rating: rating,
    reviewCount: reviewCount,
    availability: availability,
    problemTypes: problemTypes,
    bio: bio,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  factory Mentor.fromJson(Map<String, dynamic> json) {
    return Mentor(
      id: json['id']?.toString() ?? json['_id']?.toString(),
      name: '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
      email: json['email'] ?? '',
      profileImage: json['profilePhoto'] ?? json['profileImage'],
      specialization: json['specialization'],
      experience: json['experienceYears'],
      consultationFee: (json['consultationFee'])?.toDouble() ?? 500,
      rating: (json['rating'])?.toDouble(),
      reviewCount: json['reviewCount'],
      availability: json['availability'],
      problemTypes: json['problemTypes'] != null ? List<String>.from(json['problemTypes']) : null,
      bio: json['shortBio'],
    );
  }
}

class BusinessCoach extends Professional {
  BusinessCoach({
    String? id,
    required String name,
    required String email,
    String? profileImage,
    String? specialization,
    int? experience,
    double? consultationFee,
    double? rating,
    int? reviewCount,
    String? availability,
    List<String>? problemTypes,
    String? bio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
    id: id,
    name: name,
    email: email,
    role: 'business_coach',
    profileImage: profileImage,
    specialization: specialization,
    experience: experience,
    consultationFee: consultationFee ?? 1000,
    rating: rating,
    reviewCount: reviewCount,
    availability: availability,
    problemTypes: problemTypes,
    bio: bio,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  factory BusinessCoach.fromJson(Map<String, dynamic> json) {
    return BusinessCoach(
      id: json['id']?.toString() ?? json['_id']?.toString(),
      name: '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
      email: json['email'] ?? '',
      profileImage: json['profilePhoto'] ?? json['profileImage'],
      specialization: json['specialization'],
      experience: json['experienceYears'],
      consultationFee: (json['consultationFee'])?.toDouble() ?? 1000,
      rating: (json['rating'])?.toDouble(),
      reviewCount: json['reviewCount'],
      availability: json['availability'],
      problemTypes: json['problemTypes'] != null ? List<String>.from(json['problemTypes']) : null,
      bio: json['shortBio'],
    );
  }
}

class Buddy extends Professional {
  Buddy({
    String? id,
    required String name,
    required String email,
    String? profileImage,
    String? specialization,
    int? experience,
    double? consultationFee,
    double? rating,
    int? reviewCount,
    String? availability,
    List<String>? problemTypes,
    String? bio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
    id: id,
    name: name,
    email: email,
    role: 'buddy',
    profileImage: profileImage,
    specialization: specialization,
    experience: experience,
    consultationFee: consultationFee ?? 200,
    rating: rating,
    reviewCount: reviewCount,
    availability: availability,
    problemTypes: problemTypes,
    bio: bio,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  factory Buddy.fromJson(Map<String, dynamic> json) {
    return Buddy(
      id: json['id']?.toString() ?? json['_id']?.toString(),
      name: '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
      email: json['email'] ?? '',
      profileImage: json['profilePhoto'] ?? json['profileImage'],
      specialization: json['specialization'],
      experience: json['experienceYears'],
      consultationFee: (json['consultationFee'])?.toDouble() ?? 200,
      rating: (json['rating'])?.toDouble(),
      reviewCount: json['reviewCount'],
      availability: json['availability'],
      problemTypes: json['problemTypes'] != null ? List<String>.from(json['problemTypes']) : null,
      bio: json['shortBio'],
    );
  }
}
