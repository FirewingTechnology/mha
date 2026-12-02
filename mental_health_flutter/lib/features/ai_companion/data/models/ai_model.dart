class AIModel {
  final String recommendation;
  final String mood;

  AIModel({
    required this.recommendation,
    required this.mood,
  });

  factory AIModel.fromJson(Map<String, dynamic> json) {
    return AIModel(
      recommendation: json['recommendation'] ?? json['summary'] ?? '',
      mood: json['mood'] ?? 'Neutral',
    );
  }
}
