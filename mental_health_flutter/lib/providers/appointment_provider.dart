import 'package:flutter/foundation.dart';
import '../models/appointment_model.dart';
import '../models/user_model.dart';
import '../services/appointment_service.dart';

class AppointmentProvider with ChangeNotifier {
  final AppointmentService _appointmentService = AppointmentService();
  
  List<Appointment> _appointments = [];
  List<Doctor> _doctors = [];
  List<Counselor> _counselors = [];
  List<Department> _departments = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  List<Appointment> get appointments => _appointments;
  List<Doctor> get doctors => _doctors;
  List<Counselor> get counselors => _counselors;
  List<Department> get departments => _departments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Get appointments
  Future<void> fetchAppointments({
    String? status,
    String? patientId,
    String? doctorId,
    String? counselorId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _appointments = await _appointmentService.getAppointments(
        status: status,
        patientId: patientId,
        doctorId: doctorId,
        counselorId: counselorId,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Create appointment
  Future<bool> createAppointment({
    required String patientId,
    String? doctorId,
    String? counselorId,
    required DateTime scheduledAt,
    required String reason,
    int duration = 30,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final appointment = await _appointmentService.createAppointment(
        patientId: patientId,
        doctorId: doctorId,
        counselorId: counselorId,
        scheduledAt: scheduledAt,
        reason: reason,
        duration: duration,
      );
      
      if (appointment != null) {
        _appointments.insert(0, appointment);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Cancel appointment
  Future<bool> cancelAppointment(String id, {String? reason}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final success = await _appointmentService.cancelAppointment(id, reason: reason);
      
      if (success) {
        final index = _appointments.indexWhere((a) => a.id == id);
        if (index != -1) {
          _appointments[index] = _appointments[index].copyWith(status: 'cancelled');
        }
      }
      
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Get doctors
  Future<void> fetchDoctors({String? departmentId, String? specialization}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _doctors = await _appointmentService.getDoctors(
        departmentId: departmentId,
        specialization: specialization,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Get counselors
  Future<void> fetchCounselors({String? specialization}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _counselors = await _appointmentService.getCounselors(
        specialization: specialization,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Get departments
  Future<void> fetchDepartments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _departments = await _appointmentService.getDepartments();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

// Extension for copyWith
extension AppointmentExtension on Appointment {
  Appointment copyWith({
    String? id,
    String? patientId,
    String? doctorId,
    String? counselorId,
    DateTime? scheduledAt,
    int? duration,
    String? status,
    String? reason,
    String? notes,
    String? prescription,
    double? fee,
    bool? isPaid,
    String? paymentId,
    String? meetingLink,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      counselorId: counselorId ?? this.counselorId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      notes: notes ?? this.notes,
      prescription: prescription ?? this.prescription,
      fee: fee ?? this.fee,
      isPaid: isPaid ?? this.isPaid,
      paymentId: paymentId ?? this.paymentId,
      meetingLink: meetingLink ?? this.meetingLink,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
