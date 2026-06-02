import '../config/app_config.dart';
import '../utils/logger.dart';
import 'api_service.dart';

class AssessmentQuestion {
  final String id;
  final String text;
  final String type; // text, radio, checkbox, scale
  final List<String>? options;
  final int? minValue;
  final int? maxValue;
  final String? category;

  AssessmentQuestion({
    required this.id,
    required this.text,
    required this.type,
    this.options,
    this.minValue,
    this.maxValue,
    this.category,
  });

  factory AssessmentQuestion.fromJson(Map<String, dynamic> json) {
    return AssessmentQuestion(
      id: json['id'] ?? json['_id'] ?? '',
      text: json['text'] ?? '',
      type: json['type'] ?? 'text',
      options: (json['options'] as List<dynamic>?)
          ?.map((o) => o.toString())
          .toList(),
      minValue: json['min_value'] ?? json['minValue'],
      maxValue: json['max_value'] ?? json['maxValue'],
      category: json['category'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'type': type,
      if (options != null) 'options': options,
      if (minValue != null) 'min_value': minValue,
      if (maxValue != null) 'max_value': maxValue,
      if (category != null) 'category': category,
    };
  }
}

class AssessmentResponse {
  final String questionId;
  final dynamic answer; // Can be String, int, List<String>, etc.

  AssessmentResponse({
    required this.questionId,
    required this.answer,
  });

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'answer': answer,
    };
  }
}

class AssessmentResult {
  final String id;
  final String patientId;
  final String assessmentType; // PHQ-9, GAD-7, etc.
  final DateTime completedAt;
  final int? totalScore;
  final String? severity; // mild, moderate, severe, etc.
  final Map<String, dynamic>? categoryScores;
  final String? recommendation;
  final String? notes;

  AssessmentResult({
    required this.id,
    required this.patientId,
    required this.assessmentType,
    required this.completedAt,
    this.totalScore,
    this.severity,
    this.categoryScores,
    this.recommendation,
    this.notes,
  });

  factory AssessmentResult.fromJson(Map<String, dynamic> json) {
    return AssessmentResult(
      id: json['id'] ?? json['_id'] ?? '',
      patientId: json['patient_id'] ?? json['patientId'] ?? '',
      assessmentType: json['assessment_type'] ?? json['assessmentType'] ?? '',
      completedAt: DateTime.parse(
          json['completed_at'] ?? json['completedAt'] ?? DateTime.now().toString()),
      totalScore: json['total_score'] ?? json['totalScore'],
      severity: json['severity'],
      categoryScores: json['category_scores'] ?? json['categoryScores'],
      recommendation: json['recommendation'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patient_id': patientId,
      'assessment_type': assessmentType,
      'completed_at': completedAt.toIso8601String(),
      if (totalScore != null) 'total_score': totalScore,
      if (severity != null) 'severity': severity,
      if (categoryScores != null) 'category_scores': categoryScores,
      if (recommendation != null) 'recommendation': recommendation,
      if (notes != null) 'notes': notes,
    };
  }
}

class Assessment {
  final String id;
  final String title;
  final String? description;
  final String type; // PHQ-9, GAD-7, etc.
  final List<AssessmentQuestion> questions;
  final int estimatedTime; // in minutes
  final String? category;

  Assessment({
    required this.id,
    required this.title,
    this.description,
    required this.type,
    required this.questions,
    this.estimatedTime = 10,
    this.category,
  });

  factory Assessment.fromJson(Map<String, dynamic> json) {
    return Assessment(
      id: json['id'] ?? json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      type: json['type'] ?? '',
      questions: (json['questions'] as List<dynamic>?)
              ?.map((q) => AssessmentQuestion.fromJson(q))
              .toList() ??
          [],
      estimatedTime: json['estimated_time'] ??
          json['estimatedTime'] ??
          10,
      category: json['category'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      if (description != null) 'description': description,
      'type': type,
      'questions': questions.map((q) => q.toJson()).toList(),
      'estimated_time': estimatedTime,
      if (category != null) 'category': category,
    };
  }
}

class AssessmentService {
  final ApiService _apiService = ApiService();

  static const String _endpoint = '/assessment';

  // Get available assessments
  Future<List<Assessment>> getAvailableAssessments({
    String? category,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (category != null) queryParams['category'] = category;

      final response = await _apiService.get(
        _endpoint,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map
            ? response.data['assessments'] ??
                response.data['data'] ??
                []
            : response.data;
        return data.map((json) => Assessment.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      Logger.error(
          'Error getting available assessments', 'AssessmentService', e);
      return [];
    }
  }

  // Get specific assessment details
  Future<Assessment?> getAssessmentDetails(String assessmentId) async {
    try {
      final response = await _apiService.get('$_endpoint/$assessmentId');

      if (response.statusCode == 200) {
        return Assessment.fromJson(response.data);
      }

      return null;
    } catch (e) {
      Logger.error('Error getting assessment details', 'AssessmentService', e);
      return null;
    }
  }

  // Submit assessment responses
  Future<AssessmentResult?> submitAssessment({
    required String assessmentId,
    required List<AssessmentResponse> responses,
  }) async {
    try {
      final response = await _apiService.post(
        '$_endpoint/$assessmentId/submit',
        data: {
          'responses': responses.map((r) => r.toJson()).toList(),
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return AssessmentResult.fromJson(response.data);
      }

      return null;
    } catch (e) {
      Logger.error('Error submitting assessment', 'AssessmentService', e);
      rethrow;
    }
  }

  // Get assessment results for user
  Future<List<AssessmentResult>> getAssessmentResults({
    String? assessmentType,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (assessmentType != null) queryParams['type'] = assessmentType;
      if (startDate != null) queryParams['start_date'] = startDate.toIso8601String();
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();

      final response = await _apiService.get(
        '$_endpoint/results',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map
            ? response.data['results'] ??
                response.data['data'] ??
                []
            : response.data;
        return data.map((json) => AssessmentResult.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      Logger.error(
          'Error getting assessment results', 'AssessmentService', e);
      return [];
    }
  }

  // Get specific result
  Future<AssessmentResult?> getAssessmentResultById(String resultId) async {
    try {
      final response = await _apiService.get('$_endpoint/results/$resultId');

      if (response.statusCode == 200) {
        return AssessmentResult.fromJson(response.data);
      }

      return null;
    } catch (e) {
      Logger.error(
          'Error getting assessment result', 'AssessmentService', e);
      return null;
    }
  }

  // Get latest assessment result
  Future<AssessmentResult?> getLatestAssessmentResult(
      String assessmentType) async {
    try {
      final results = await getAssessmentResults(
        assessmentType: assessmentType,
        limit: 1,
      );

      return results.isNotEmpty ? results.first : null;
    } catch (e) {
      Logger.error(
          'Error getting latest assessment result', 'AssessmentService', e);
      return null;
    }
  }

  // Get assessment progress tracking
  Future<Map<String, dynamic>?> getAssessmentProgress(
      String assessmentType) async {
    try {
      final response = await _apiService.get(
        '$_endpoint/progress/$assessmentType',
      );

      if (response.statusCode == 200) {
        return response.data;
      }

      return null;
    } catch (e) {
      Logger.error(
          'Error getting assessment progress', 'AssessmentService', e);
      return null;
    }
  }

  // Save assessment as draft (for incomplete submissions)
  Future<bool> saveDraft({
    required String assessmentId,
    required List<AssessmentResponse> responses,
  }) async {
    try {
      final response = await _apiService.post(
        '$_endpoint/$assessmentId/draft',
        data: {
          'responses': responses.map((r) => r.toJson()).toList(),
        },
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      Logger.error('Error saving assessment draft', 'AssessmentService', e);
      return false;
    }
  }

  // Get draft assessment
  Future<Map<String, dynamic>?> getDraft(String assessmentId) async {
    try {
      final response = await _apiService.get('$_endpoint/$assessmentId/draft');

      if (response.statusCode == 200) {
        return response.data;
      }

      return null;
    } catch (e) {
      Logger.error('Error getting assessment draft', 'AssessmentService', e);
      return null;
    }
  }

  // Delete draft
  Future<bool> deleteDraft(String assessmentId) async {
    try {
      final response =
          await _apiService.delete('$_endpoint/$assessmentId/draft');

      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error deleting assessment draft', 'AssessmentService', e);
      return false;
    }
  }

  // Get recommendations based on assessment result
  Future<Map<String, dynamic>?> getRecommendations(
      String resultId) async {
    try {
      final response =
          await _apiService.get('$_endpoint/results/$resultId/recommendations');

      if (response.statusCode == 200) {
        return response.data;
      }

      return null;
    } catch (e) {
      Logger.error(
          'Error getting recommendations', 'AssessmentService', e);
      return null;
    }
  }
}
