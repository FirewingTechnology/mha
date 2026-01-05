import '../config/app_config.dart';
import '../models/appointment_model.dart';
import '../models/user_model.dart';
import '../utils/logger.dart';
import 'api_service.dart';

class AppointmentService {
  final ApiService _apiService = ApiService();
  
  // Get all appointments
  Future<List<Appointment>> getAppointments({
    String? status,
    String? patientId,
    String? doctorId,
    String? counselorId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      
      if (status != null) queryParams['status'] = status;
      if (patientId != null) queryParams['patient_id'] = patientId;
      if (doctorId != null) queryParams['doctor_id'] = doctorId;
      if (counselorId != null) queryParams['counselor_id'] = counselorId;
      
      final response = await _apiService.get(
        AppConfig.getAppointmentsEndpoint,
        queryParameters: queryParams,
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map 
            ? response.data['appointments'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Appointment.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting appointments', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Get appointment by ID
  Future<Appointment?> getAppointmentById(String id) async {
    try {
      final response = await _apiService.get('${AppConfig.getAppointmentsEndpoint}/$id');
      
      if (response.statusCode == 200) {
        return Appointment.fromJson(response.data);
      }
      
      return null;
    } catch (e) {
      Logger.error('Error getting appointment', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Create appointment
  Future<Appointment?> createAppointment({
    required String patientId,
    String? doctorId,
    String? counselorId,
    required DateTime scheduledAt,
    required String reason,
    int duration = 30,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.createAppointmentEndpoint,
        data: {
          'patient_id': patientId,
          if (doctorId != null) 'doctor_id': doctorId,
          if (counselorId != null) 'counselor_id': counselorId,
          'scheduled_at': scheduledAt.toIso8601String(),
          'reason': reason,
          'duration': duration,
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Appointment.fromJson(response.data);
      }
      
      return null;
    } catch (e) {
      Logger.error('Error creating appointment', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Update appointment
  Future<Appointment?> updateAppointment(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiService.put(
        '${AppConfig.updateAppointmentEndpoint}/$id',
        data: data,
      );
      
      if (response.statusCode == 200) {
        return Appointment.fromJson(response.data);
      }
      
      return null;
    } catch (e) {
      Logger.error('Error updating appointment', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Cancel appointment
  Future<bool> cancelAppointment(String id, {String? reason}) async {
    try {
      final response = await _apiService.put(
        '${AppConfig.cancelAppointmentEndpoint}/$id',
        data: {
          'status': 'cancelled',
          if (reason != null) 'cancellation_reason': reason,
        },
      );
      
      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error cancelling appointment', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Complete appointment
  Future<bool> completeAppointment(String id, {String? notes, String? prescription}) async {
    try {
      final response = await _apiService.put(
        '${AppConfig.updateAppointmentEndpoint}/$id',
        data: {
          'status': 'completed',
          if (notes != null) 'notes': notes,
          if (prescription != null) 'prescription': prescription,
        },
      );
      
      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error completing appointment', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Get doctor availability
  Future<List<DoctorAvailability>> getDoctorAvailability(String doctorId) async {
    try {
      final response = await _apiService.get(
        '${AppConfig.getDoctorAvailabilityEndpoint}/$doctorId',
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map 
            ? response.data['availability'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => DoctorAvailability.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting doctor availability', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Get counselor availability
  Future<List<CounselorAvailability>> getCounselorAvailability(String counselorId) async {
    try {
      final response = await _apiService.get(
        '${AppConfig.getCounselorAvailabilityEndpoint}/$counselorId',
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map 
            ? response.data['availability'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => CounselorAvailability.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting counselor availability', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Update availability (for doctors/counselors)
  Future<bool> updateAvailability(List<Map<String, dynamic>> availability) async {
    try {
      final response = await _apiService.put(
        AppConfig.updateAvailabilityEndpoint,
        data: {'availability': availability},
      );
      
      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error updating availability', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Get all doctors
  Future<List<Doctor>> getDoctors({String? departmentId, String? specialization}) async {
    try {
      final queryParams = <String, dynamic>{};
      
      if (departmentId != null) queryParams['department_id'] = departmentId;
      if (specialization != null) queryParams['specialization'] = specialization;
      
      final response = await _apiService.get(
        AppConfig.getDoctorsEndpoint,
        queryParameters: queryParams,
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map 
            ? response.data['doctors'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Doctor.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting doctors', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Get doctors with advanced filters (search, pagination, etc.)
  Future<Map<String, dynamic>> getDoctorsWithFilters(Map<String, dynamic> params) async {
    try {
      final response = await _apiService.get(
        AppConfig.getDoctorsEndpoint,
        queryParameters: params,
      );
      
      if (response.statusCode == 200) {
        final responseData = response.data is Map ? response.data : {'data': response.data};
        
        // Parse doctors list
        final List<dynamic> doctorsList = responseData['doctors'] ?? 
                                          responseData['data'] ?? [];
        final doctors = doctorsList.map((json) => Doctor.fromJson(json)).toList();
        
        // Parse pagination info
        final int totalPages = responseData['totalPages'] ?? 
                               ((responseData['total'] ?? 0) / (params['limit'] ?? 9)).ceil();
        
        return {
          'doctors': doctors,
          'totalPages': totalPages,
          'total': responseData['total'] ?? doctors.length,
        };
      }
      
      return {'doctors': [], 'totalPages': 1, 'total': 0};
    } catch (e) {
      Logger.error('Error getting doctors with filters', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Get all counselors
  Future<List<Counselor>> getCounselors({String? specialization}) async {
    try {
      final queryParams = <String, dynamic>{};
      
      if (specialization != null) queryParams['specialization'] = specialization;
      
      final response = await _apiService.get(
        AppConfig.getCounselorsEndpoint,
        queryParameters: queryParams,
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map 
            ? response.data['counselors'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Counselor.fromJson(json)).toList();
      }
      
      return [];
    } catch (e) {
      Logger.error('Error getting counselors', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Get counselors with advanced filters (search, pagination, etc.)
  Future<Map<String, dynamic>> getCounselorsWithFilters(Map<String, dynamic> params) async {
    try {
      final response = await _apiService.get(
        AppConfig.getCounselorsEndpoint,
        queryParameters: params,
      );
      
      if (response.statusCode == 200) {
        final responseData = response.data is Map ? response.data : {'data': response.data};
        
        // Parse counselors list
        final List<dynamic> counselorsList = responseData['counselors'] ?? 
                                             responseData['data'] ?? [];
        final counselors = counselorsList.map((json) => Counselor.fromJson(json)).toList();
        
        // Parse pagination info
        final int totalPages = responseData['totalPages'] ?? 
                               ((responseData['total'] ?? 0) / (params['limit'] ?? 9)).ceil();
        
        return {
          'counselors': counselors,
          'totalPages': totalPages,
          'total': responseData['total'] ?? counselors.length,
        };
      }
      
      return {'counselors': [], 'totalPages': 1, 'total': 0};
    } catch (e) {
      Logger.error('Error getting counselors with filters', 'AppointmentService', e);
      rethrow;
    }
  }
  
  // Get departments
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
      Logger.error('Error getting departments', 'AppointmentService', e);
      rethrow;
    }
  }
}
