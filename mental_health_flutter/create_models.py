import os

def create_file(path, content):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)

wallet_model = '''class WalletModel {
  final String id;
  final double balance;
  final String currency;

  WalletModel({required this.id, required this.balance, required this.currency});

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'] ?? '',
      balance: (json['balance'] ?? 0.0).toDouble(),
      currency: json['currency'] ?? 'USD',
    );
  }
}
'''

notification_model = '''class NotificationModel {
  final String id;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
    );
  }
}
'''

community_model = '''class CommunityModel {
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
'''

course_model = '''class CourseModel {
  final String id;
  final String title;
  final String description;
  final String instructor;
  final String thumbnailUrl;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.instructor,
    this.thumbnailUrl = '',
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      instructor: json['instructor'] ?? '',
      thumbnailUrl: json['thumbnailUrl'] ?? '',
    );
  }
}
'''

create_file('lib/features/wallet/data/models/wallet_model.dart', wallet_model)
create_file('lib/features/notifications/data/models/notification_model.dart', notification_model)
create_file('lib/features/community/data/models/community_model.dart', community_model)
create_file('lib/features/course/data/models/course_model.dart', course_model)
print("Created missing models.")
