class ExpertModel {
  final String id;
  final String fullName;
  final String role;
  final String liveStatus;
  final double rating;
  final double chatRatePerMin;
  final double callRatePerMin;
  final double videoRatePerMin;
  final String? profilePhoto;
  final int totalReviews;
  final int experienceYears;
  final List<String> languages;
  final String? specialization;
  final String? shortBio;

  ExpertModel({
    required this.id,
    required this.fullName,
    required this.role,
    required this.liveStatus,
    required this.rating,
    required this.chatRatePerMin,
    required this.callRatePerMin,
    required this.videoRatePerMin,
    this.profilePhoto,
    this.totalReviews = 0,
    this.experienceYears = 5,
    this.languages = const ['English', 'Hindi'],
    this.specialization,
    this.shortBio,
  });

  factory ExpertModel.fromJson(Map<String, dynamic> json) {
    String buildName() {
      if (json['fullName'] != null && json['fullName'].toString().trim().isNotEmpty) {
        return json['fullName'].toString();
      }
      if (json['name'] != null && json['name'].toString().trim().isNotEmpty) {
        return json['name'].toString();
      }
      final first = json['firstName']?.toString().trim() ?? '';
      final last = json['lastName']?.toString().trim() ?? '';
      final combined = '$first $last'.trim();
      if (combined.isNotEmpty) return combined;
      return 'Unknown';
    }

    final rawStatus = (json['liveStatus'] ?? json['status'] ?? json['availability'] ?? (json['isOnline'] == true ? 'online' : 'offline')).toString().toLowerCase();

    List<String> parseLanguages() {
      final raw = json['languages'] ?? json['language'];
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      if (raw is String && raw.isNotEmpty) {
        return raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      }
      return const ['English', 'Hindi'];
    }

    String? parseSpecialization() {
      final raw = json['specialization'];
      if (raw is List) return raw.map((e) => e.toString()).join(', ');
      if (raw is String) return raw;
      return null;
    }

    final expRaw = json['experienceYears'] ?? json['experience'];
    int expYears = 5;
    if (expRaw is num) {
      expYears = expRaw.toInt();
    } else if (expRaw is String) {
      expYears = int.tryParse(expRaw) ?? 5;
    }

    return ExpertModel(
      id: (json['_id'] ?? json['id'] ?? json['userId'] ?? '').toString(),
      fullName: buildName(),
      role: (json['role'] ?? '').toString(),
      liveStatus: rawStatus,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      chatRatePerMin: (json['chatRatePerMin'] as num?)?.toDouble() ?? (json['chargePerMinute'] as num?)?.toDouble() ?? 0.0,
      callRatePerMin: (json['callRatePerMin'] as num?)?.toDouble() ?? (json['chargePerMinute'] as num?)?.toDouble() ?? 0.0,
      videoRatePerMin: (json['videoRatePerMin'] as num?)?.toDouble() ?? (json['chargePerMinute'] as num?)?.toDouble() ?? 0.0,
      profilePhoto: json['profilePhoto'] ?? json['profilePicture'] ?? json['avatar'],
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? (json['reviewsCount'] as num?)?.toInt() ?? 0,
      experienceYears: expYears,
      languages: parseLanguages(),
      specialization: parseSpecialization(),
      shortBio: (json['shortBio'] ?? json['bio'])?.toString(),
    );
  }
}
