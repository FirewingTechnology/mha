class CommunityModel {
  final String id;
  final String name;
  final String description;
  final int memberCount;

  CommunityModel({
    required this.id,
    required this.name,
    required this.description,
    this.memberCount = 0,
  });

  factory CommunityModel.fromJson(Map<String, dynamic> json) {
    return CommunityModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      memberCount: json['memberCount'] ?? 0,
    );
  }
}
