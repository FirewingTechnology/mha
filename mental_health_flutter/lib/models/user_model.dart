class User {
  final String? id;
  final String email;
  final String? password;
  final String? fullName;
  final String? phoneNumber;
  final String role;
  final bool? isActive;
  final bool? isEmailVerified;
  final String? profilePicture;
  final String? patientId;
  final String? psychiatristId;
  final String? counselorId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  User({
    this.id,
    required this.email,
    this.password,
    this.fullName,
    this.phoneNumber,
    required this.role,
    this.isActive,
    this.isEmailVerified,
    this.profilePicture,
    this.patientId,
    this.psychiatristId,
    this.counselorId,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString(),
      email: json['email'] ?? '',
      password: json['password'],
      fullName: json['full_name'] ?? json['fullName'],
      phoneNumber: json['phone_number'] ?? json['phoneNumber'],
      role: json['role'] ?? 'patient',
      isActive: json['is_active'] ?? json['isActive'] ?? true,
      isEmailVerified: json['is_email_verified'] ?? json['isEmailVerified'] ?? false,
      profilePicture: json['profile_picture'] ?? json['profilePicture'],
      patientId: json['patient_id'] ?? json['patientId'],
      psychiatristId: json['psychiatrist_id'] ?? json['psychiatristId'] ?? json['doctorId'],
      counselorId: json['counselor_id'] ?? json['counselorId'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'email': email,
      if (password != null) 'password': password,
      if (fullName != null) 'full_name': fullName,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      'role': role,
      if (isActive != null) 'is_active': isActive,
      if (isEmailVerified != null) 'is_email_verified': isEmailVerified,
      if (profilePicture != null) 'profile_picture': profilePicture,
      if (patientId != null) 'patient_id': patientId,
      if (psychiatristId != null) 'psychiatrist_id': psychiatristId,
      if (counselorId != null) 'counselor_id': counselorId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? password,
    String? fullName,
    String? phoneNumber,
    String? role,
    bool? isActive,
    bool? isEmailVerified,
    String? profilePicture,
    String? patientId,
    String? psychiatristId,
    String? counselorId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      profilePicture: profilePicture ?? this.profilePicture,
      patientId: patientId ?? this.patientId,
      psychiatristId: psychiatristId ?? this.psychiatristId,
      counselorId: counselorId ?? this.counselorId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Patient {
  final String? id;
  final String userId;
  final String? address;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? emergencyContact;
  final String? medicalHistory;
  final String? currentMedications;
  final String? allergies;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional user data
  User? user;

  Patient({
    this.id,
    required this.userId,
    this.address,
    this.dateOfBirth,
    this.gender,
    this.emergencyContact,
    this.medicalHistory,
    this.currentMedications,
    this.allergies,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      address: json['address'],
      dateOfBirth: json['date_of_birth'] != null ? DateTime.parse(json['date_of_birth']) : 
                   json['dateOfBirth'] != null ? DateTime.parse(json['dateOfBirth']) : null,
      gender: json['gender'],
      emergencyContact: json['emergency_contact'] ?? json['emergencyContact'],
      medicalHistory: json['medical_history'] ?? json['medicalHistory'],
      currentMedications: json['current_medications'] ?? json['currentMedications'],
      allergies: json['allergies'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      if (address != null) 'address': address,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth!.toIso8601String(),
      if (gender != null) 'gender': gender,
      if (emergencyContact != null) 'emergency_contact': emergencyContact,
      if (medicalHistory != null) 'medical_history': medicalHistory,
      if (currentMedications != null) 'current_medications': currentMedications,
      if (allergies != null) 'allergies': allergies,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (user != null) 'user': user!.toJson(),
    };
  }
}

class Doctor {
  final String? id;
  final String userId;
  final String? departmentId;
  final String? licenseNumber;
  final String? specialization;
  final int? yearsOfExperience;
  final String? qualifications;
  final String? bio;
  final double? consultationFee;
  final double? rating;
  final int? totalReviews;
  final bool? isAvailable;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  User? user;
  Department? department;

  String get name => user?.fullName ?? 'Unknown';
  String? get profileImage => user?.profilePicture;
  int get reviewCount => totalReviews ?? 0;
  String get availability => (isAvailable ?? false) ? 'available' : 'offline';

  Doctor({
    this.id,
    required this.userId,
    this.departmentId,
    this.licenseNumber,
    this.specialization,
    this.yearsOfExperience,
    this.qualifications,
    this.bio,
    this.consultationFee,
    this.rating,
    this.totalReviews,
    this.isAvailable,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.department,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      departmentId: json['department_id']?.toString() ?? json['departmentId']?.toString(),
      licenseNumber: json['license_number'] ?? json['licenseNumber'],
      specialization: json['specialization'],
      yearsOfExperience: json['years_of_experience'] ?? json['yearsOfExperience'],
      qualifications: json['qualifications'],
      bio: json['bio'],
      consultationFee: json['consultation_fee']?.toDouble() ?? json['consultationFee']?.toDouble(),
      rating: json['rating']?.toDouble(),
      totalReviews: json['total_reviews'] ?? json['totalReviews'],
      isAvailable: json['is_available'] ?? json['isAvailable'] ?? true,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      department: json['department'] != null ? Department.fromJson(json['department']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      if (departmentId != null) 'department_id': departmentId,
      if (licenseNumber != null) 'license_number': licenseNumber,
      if (specialization != null) 'specialization': specialization,
      if (yearsOfExperience != null) 'years_of_experience': yearsOfExperience,
      if (qualifications != null) 'qualifications': qualifications,
      if (bio != null) 'bio': bio,
      if (consultationFee != null) 'consultation_fee': consultationFee,
      if (rating != null) 'rating': rating,
      if (totalReviews != null) 'total_reviews': totalReviews,
      if (isAvailable != null) 'is_available': isAvailable,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (user != null) 'user': user!.toJson(),
      if (department != null) 'department': department!.toJson(),
    };
  }

  // Getter for compatibility with other code that expects 'experience'
  int? get experience => yearsOfExperience;
}

class Counselor {
  final String? id;
  final String userId;
  final String? licenseNumber;
  final String? specialization;
  final int? yearsOfExperience;
  final String? qualifications;
  final String? bio;
  final double? consultationFee;
  final double? rating;
  final int? totalReviews;
  final bool? isAvailable;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  User? user;

  Counselor({
    this.id,
    required this.userId,
    this.licenseNumber,
    this.specialization,
    this.yearsOfExperience,
    this.qualifications,
    this.bio,
    this.consultationFee,
    this.rating,
    this.totalReviews,
    this.isAvailable,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Counselor.fromJson(Map<String, dynamic> json) {
    return Counselor(
      id: json['id']?.toString(),
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      licenseNumber: json['license_number'] ?? json['licenseNumber'],
      specialization: json['specialization'],
      yearsOfExperience: json['years_of_experience'] ?? json['yearsOfExperience'],
      qualifications: json['qualifications'],
      bio: json['bio'],
      consultationFee: json['consultation_fee']?.toDouble() ?? json['consultationFee']?.toDouble(),
      rating: json['rating']?.toDouble(),
      totalReviews: json['total_reviews'] ?? json['totalReviews'],
      isAvailable: json['is_available'] ?? json['isAvailable'] ?? true,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      if (licenseNumber != null) 'license_number': licenseNumber,
      if (specialization != null) 'specialization': specialization,
      if (yearsOfExperience != null) 'years_of_experience': yearsOfExperience,
      if (qualifications != null) 'qualifications': qualifications,
      if (bio != null) 'bio': bio,
      if (consultationFee != null) 'consultation_fee': consultationFee,
      if (rating != null) 'rating': rating,
      if (totalReviews != null) 'total_reviews': totalReviews,
      if (isAvailable != null) 'is_available': isAvailable,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (user != null) 'user': user!.toJson(),
    };
  }
}

class Department {
  final String? id;
  final String name;
  final String? description;
  final String? headOfDepartment;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Department({
    this.id,
    required this.name,
    this.description,
    this.headOfDepartment,
    this.createdAt,
    this.updatedAt,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      description: json['description'],
      headOfDepartment: json['head_of_department'] ?? json['headOfDepartment'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      if (description != null) 'description': description,
      if (headOfDepartment != null) 'head_of_department': headOfDepartment,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }
}

class Psychiatrist {
  final String? id;
  final String userId;
  final String? licenseNumber;
  final String? specialization;
  final int? experience;
  final String? qualifications;
  final String? bio;
  final double? consultationFee;
  final double? rating;
  final int? reviewCount;
  final bool? availability;
  final String? profileImage;
  final List<String>? problemTypes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  // Additional data
  User? user;

  String get name => user?.fullName ?? 'Unknown';

  Psychiatrist({
    this.id,
    required this.userId,
    this.licenseNumber,
    this.specialization,
    this.experience,
    this.qualifications,
    this.bio,
    this.consultationFee,
    this.rating,
    this.reviewCount,
    this.availability,
    this.profileImage,
    this.problemTypes,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Psychiatrist.fromJson(Map<String, dynamic> json) {
    return Psychiatrist(
      id: json['id']?.toString() ?? json['_id']?.toString(),
      userId: json['user_id']?.toString() ?? json['userId']?.toString() ?? '',
      licenseNumber: json['license_number'] ?? json['licenseNumber'] ?? json['licenseNumber'],
      specialization: json['specialization'] ?? '',
      experience: json['experience_years'] ?? json['experienceYears'] ?? json['experience'] ?? 0,
      qualifications: json['qualifications'] ?? '',
      bio: json['shortBio'] ?? json['bio'],
      consultationFee: (json['consultation_fee'] ?? json['consultationFee'])?.toDouble() ?? 500.0,
      rating: (json['rating'])?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] ?? json['reviewCount'] ?? 0,
      availability: (json['availability'] == 'available' || json['availability'] == 'online') ? true : false,
      profileImage: json['profile_image'] ?? json['profileImage'] ?? json['profilePhoto'],
      problemTypes: json['problemTypes'] != null 
          ? List<String>.from(json['problemTypes'])
          : (json['problem_types'] != null ? List<String>.from(json['problem_types']) : null),
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
      user: json['user'] != null && json['user'] is Map<String, dynamic> ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      if (licenseNumber != null) 'license_number': licenseNumber,
      if (specialization != null) 'specialization': specialization,
      if (experience != null) 'experience': experience,
      if (qualifications != null) 'qualifications': qualifications,
      if (bio != null) 'bio': bio,
      if (consultationFee != null) 'consultation_fee': consultationFee,
      if (rating != null) 'rating': rating,
      if (reviewCount != null) 'review_count': reviewCount,
      if (availability != null) 'availability': availability,
      if (profileImage != null) 'profile_image': profileImage,
      if (problemTypes != null) 'problemTypes': problemTypes,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (user != null) 'user': user!.toJson(),
    };
  }
}

