import '../config/app_config.dart';
import '../models/user_model.dart';
import '../utils/logger.dart';
import 'api_service.dart';

class Department {
  final String id;
  final String name;
  final String? description;
  final String? icon;
  final int? doctorCount;
  final int? counselorCount;

  Department({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.doctorCount,
    this.counselorCount,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      icon: json['icon'],
      doctorCount: json['doctor_count'] ?? json['doctorCount'],
      counselorCount: json['counselor_count'] ?? json['counselorCount'],
    );
  }
}

class DepartmentService {
  final ApiService _apiService = ApiService();

  // Get all departments
  Future<List<Department>> getDepartments() async {
    try {
      final response = await _apiService.get(AppConfig.getDepartmentsEndpoint);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map
            ? response.data['departments'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Department.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      Logger.error('Error getting departments', 'DepartmentService', e);
      return [];
    }
  }

  // Get department by ID
  Future<Department?> getDepartmentById(String id) async {
    try {
      final response =
          await _apiService.get('${AppConfig.getDepartmentsEndpoint}/$id');

      if (response.statusCode == 200) {
        return Department.fromJson(response.data);
      }

      return null;
    } catch (e) {
      Logger.error('Error getting department', 'DepartmentService', e);
      return null;
    }
  }

  // Get doctors by department
  Future<List<Doctor>> getDoctorsByDepartment(String departmentId) async {
    try {
      final response = await _apiService.get(
        '${AppConfig.getDepartmentsEndpoint}/$departmentId/doctors',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map
            ? response.data['doctors'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Doctor.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      Logger.error(
          'Error getting doctors by department', 'DepartmentService', e);
      return [];
    }
  }

  // Get counselors by department
  Future<List<Counselor>> getCounselorsByDepartment(
      String departmentId) async {
    try {
      final response = await _apiService.get(
        '${AppConfig.getDepartmentsEndpoint}/$departmentId/counselors',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map
            ? response.data['counselors'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Counselor.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      Logger.error(
          'Error getting counselors by department', 'DepartmentService', e);
      return [];
    }
  }

  // Create department (admin only)
  Future<Department?> createDepartment({
    required String name,
    String? description,
    String? icon,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.getDepartmentsEndpoint,
        data: {
          'name': name,
          if (description != null) 'description': description,
          if (icon != null) 'icon': icon,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Department.fromJson(response.data);
      }

      return null;
    } catch (e) {
      Logger.error('Error creating department', 'DepartmentService', e);
      rethrow;
    }
  }

  // Update department (admin only)
  Future<bool> updateDepartment(
    String id, {
    String? name,
    String? description,
    String? icon,
  }) async {
    try {
      final response = await _apiService.put(
        '${AppConfig.getDepartmentsEndpoint}/$id',
        data: {
          if (name != null) 'name': name,
          if (description != null) 'description': description,
          if (icon != null) 'icon': icon,
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error updating department', 'DepartmentService', e);
      rethrow;
    }
  }

  // Delete department (admin only)
  Future<bool> deleteDepartment(String id) async {
    try {
      final response =
          await _apiService.delete('${AppConfig.getDepartmentsEndpoint}/$id');

      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error deleting department', 'DepartmentService', e);
      rethrow;
    }
  }
}
