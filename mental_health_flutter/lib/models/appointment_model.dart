import 'user_model.dart';

class Appointment {
  final String? id;
  final String patientId;
  final String? doctorId;
  final String? counselorId;
  final DateTime scheduledAt;
  final int duration; // in minutes
  final String status; // scheduled, completed, cancelled, no_show
  final String? reason;
  final String? notes;
  final String? prescription;
  final double? fee;
  final bool? isPaid;
  final String? paymentId;
  final String? meetingLink;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  final String? type;
  final String? doctorName;

  // Additional data
  Patient? patient;
  Doctor? doctor;
  Counselor? counselor;

  Appointment({
    this.id,
    required this.patientId,
    this.doctorId,
    this.counselorId,
    required this.scheduledAt,
    this.duration = 30,
    this.status = 'scheduled',
    this.reason,
    this.notes,
    this.prescription,
    this.fee,
    this.isPaid,
    this.paymentId,
    this.meetingLink,
    this.createdAt,
    this.updatedAt,
    this.type,
    this.doctorName,
    this.patient,
    this.doctor,
    this.counselor,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    // Parse the date field from backend - it could be date, scheduled_at, or scheduledAt
    DateTime scheduledAt;
    try {
      if (json['date'] != null) {
        if (json['date'] is String) {
          scheduledAt = DateTime.parse(json['date']);
        } else if (json['date'] is DateTime) {
          scheduledAt = json['date'];
        } else {
          scheduledAt = DateTime.now();
        }
      } else if (json['scheduled_at'] != null) {
        scheduledAt = DateTime.parse(json['scheduled_at']);
      } else if (json['scheduledAt'] != null) {
        scheduledAt = DateTime.parse(json['scheduledAt']);
      } else {
        scheduledAt = DateTime.now();
      }
    } catch (e) {
      scheduledAt = DateTime.now();
    }

    return Appointment(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      patientId: json['patient_id']?.toString() ?? json['patientId']?.toString() ?? '',
      doctorId: json['doctor_id']?.toString() ?? json['doctorId']?.toString(),
      counselorId: json['counselor_id']?.toString() ?? json['counselorId']?.toString(),
      scheduledAt: scheduledAt,
      duration: json['duration'] ?? 30,
      status: (json['status'] ?? 'scheduled').toString().toLowerCase(),
      reason: json['reason'] ?? json['reasonForVisit'],
      notes: json['notes'],
      prescription: json['prescription'],
      fee: json['fee']?.toDouble(),
      isPaid: json['is_paid'] ?? json['isPaid'],
      paymentId: json['payment_id']?.toString() ?? json['paymentId']?.toString(),
      meetingLink: json['meeting_link'] ?? json['meetingLink'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      type: json['type'] ?? json['appointment_type'],
      doctorName: json['doctorName'] ?? json['doctor_name'],
      patient: json['patient'] != null ? Patient.fromJson(json['patient']) : null,
      doctor: json['doctor'] != null ? Doctor.fromJson(json['doctor']) : null,
      counselor: json['counselor'] != null ? Counselor.fromJson(json['counselor']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'patient_id': patientId,
      if (doctorId != null) 'doctor_id': doctorId,
      if (counselorId != null) 'counselor_id': counselorId,
      'scheduled_at': scheduledAt.toIso8601String(),
      'duration': duration,
      'status': status,
      if (reason != null) 'reason': reason,
      if (notes != null) 'notes': notes,
      if (prescription != null) 'prescription': prescription,
      if (fee != null) 'fee': fee,
      if (isPaid != null) 'is_paid': isPaid,
      if (paymentId != null) 'payment_id': paymentId,
      if (meetingLink != null) 'meeting_link': meetingLink,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (type != null) 'type': type,
      if (doctorName != null) 'doctorName': doctorName,
      if (patient != null) 'patient': patient!.toJson(),
      if (doctor != null) 'doctor': doctor!.toJson(),
      if (counselor != null) 'counselor': counselor!.toJson(),
    };
  }
}

class DoctorAvailability {
  final String? id;
  final String doctorId;
  final String dayOfWeek; // monday, tuesday, etc.
  final String startTime; // HH:MM
  final String endTime; // HH:MM
  final bool isAvailable;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  Doctor? doctor;

  DoctorAvailability({
    this.id,
    required this.doctorId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.isAvailable = true,
    this.createdAt,
    this.updatedAt,
    this.doctor,
  });

  factory DoctorAvailability.fromJson(Map<String, dynamic> json) {
    return DoctorAvailability(
      id: json['id']?.toString(),
      doctorId: json['doctor_id']?.toString() ?? json['doctorId']?.toString() ?? '',
      dayOfWeek: json['day_of_week'] ?? json['dayOfWeek'] ?? '',
      startTime: json['start_time'] ?? json['startTime'] ?? '',
      endTime: json['end_time'] ?? json['endTime'] ?? '',
      isAvailable: json['is_available'] ?? json['isAvailable'] ?? true,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      doctor: json['doctor'] != null ? Doctor.fromJson(json['doctor']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'doctor_id': doctorId,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      'is_available': isAvailable,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (doctor != null) 'doctor': doctor!.toJson(),
    };
  }
}

class CounselorAvailability {
  final String? id;
  final String counselorId;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final bool isAvailable;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  
  Counselor? counselor;

  CounselorAvailability({
    this.id,
    required this.counselorId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.isAvailable = true,
    this.createdAt,
    this.updatedAt,
    this.counselor,
  });

  factory CounselorAvailability.fromJson(Map<String, dynamic> json) {
    return CounselorAvailability(
      id: json['id']?.toString(),
      counselorId: json['counselor_id']?.toString() ?? json['counselorId']?.toString() ?? '',
      dayOfWeek: json['day_of_week'] ?? json['dayOfWeek'] ?? '',
      startTime: json['start_time'] ?? json['startTime'] ?? '',
      endTime: json['end_time'] ?? json['endTime'] ?? '',
      isAvailable: json['is_available'] ?? json['isAvailable'] ?? true,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : 
                 json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : 
                 json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      counselor: json['counselor'] != null ? Counselor.fromJson(json['counselor']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'counselor_id': counselorId,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      'is_available': isAvailable,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (counselor != null) 'counselor': counselor!.toJson(),
    };
  }
}
