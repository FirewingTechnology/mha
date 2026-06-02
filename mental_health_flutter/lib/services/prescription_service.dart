import '../config/app_config.dart';
import '../utils/logger.dart';
import 'api_service.dart';

class Medicine {
  final String id;
  final String name;
  final String? dosage;
  final String? unit;
  final String? description;
  final double? price;

  Medicine({
    required this.id,
    required this.name,
    this.dosage,
    this.unit,
    this.description,
    this.price,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      dosage: json['dosage'],
      unit: json['unit'],
      description: json['description'],
      price: (json['price'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (dosage != null) 'dosage': dosage,
      if (unit != null) 'unit': unit,
      if (description != null) 'description': description,
      if (price != null) 'price': price,
    };
  }
}

class Prescription {
  final String id;
  final String patientId;
  final String doctorId;
  final DateTime issuedDate;
  final DateTime? expiryDate;
  final List<Medicine> medicines;
  final String? notes;
  final String? dosageInstructions;
  final String? duration;
  final bool? isActive;

  Prescription({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.issuedDate,
    this.expiryDate,
    required this.medicines,
    this.notes,
    this.dosageInstructions,
    this.duration,
    this.isActive,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      id: json['id'] ?? json['_id'] ?? '',
      patientId: json['patient_id'] ?? json['patientId'] ?? '',
      doctorId: json['doctor_id'] ?? json['doctorId'] ?? '',
      issuedDate: DateTime.parse(
          json['issued_date'] ?? json['issuedDate'] ?? DateTime.now().toString()),
      expiryDate: json['expiry_date'] != null || json['expiryDate'] != null
          ? DateTime.parse(json['expiry_date'] ?? json['expiryDate'])
          : null,
      medicines: (json['medicines'] as List<dynamic>?)
              ?.map((m) => Medicine.fromJson(m))
              .toList() ??
          [],
      notes: json['notes'],
      dosageInstructions: json['dosage_instructions'] ??
          json['dosageInstructions'],
      duration: json['duration'],
      isActive: json['is_active'] ?? json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'issued_date': issuedDate.toIso8601String(),
      if (expiryDate != null) 'expiry_date': expiryDate!.toIso8601String(),
      'medicines': medicines.map((m) => m.toJson()).toList(),
      if (notes != null) 'notes': notes,
      if (dosageInstructions != null) 'dosage_instructions': dosageInstructions,
      if (duration != null) 'duration': duration,
      if (isActive != null) 'is_active': isActive,
    };
  }
}

class PrescriptionService {
  final ApiService _apiService = ApiService();

  // Get all prescriptions for user
  Future<List<Prescription>> getPrescriptions({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiService.get(
        AppConfig.getPrescriptionsEndpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map
            ? response.data['prescriptions'] ??
                response.data['data'] ??
                []
            : response.data;
        return data.map((json) => Prescription.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      Logger.error('Error getting prescriptions', 'PrescriptionService', e);
      return [];
    }
  }

  // Get prescription by ID
  Future<Prescription?> getPrescriptionById(String id) async {
    try {
      final response = await _apiService
          .get('${AppConfig.getPrescriptionsEndpoint}/$id');

      if (response.statusCode == 200) {
        return Prescription.fromJson(response.data);
      }

      return null;
    } catch (e) {
      Logger.error('Error getting prescription', 'PrescriptionService', e);
      return null;
    }
  }

  // Get active prescriptions only
  Future<List<Prescription>> getActivePrescriptions() async {
    try {
      final allPrescriptions = await getPrescriptions();
      final now = DateTime.now();

      return allPrescriptions.where((p) {
        final isNotExpired =
            p.expiryDate == null || p.expiryDate!.isAfter(now);
        return p.isActive != false && isNotExpired;
      }).toList();
    } catch (e) {
      Logger.error(
          'Error getting active prescriptions', 'PrescriptionService', e);
      return [];
    }
  }

  // Create prescription (doctor only)
  Future<Prescription?> createPrescription({
    required String patientId,
    required List<Medicine> medicines,
    String? notes,
    String? dosageInstructions,
    String? duration,
    DateTime? expiryDate,
  }) async {
    try {
      final response = await _apiService.post(
        AppConfig.createPrescriptionEndpoint,
        data: {
          'patient_id': patientId,
          'medicines': medicines.map((m) => m.toJson()).toList(),
          if (notes != null) 'notes': notes,
          if (dosageInstructions != null)
            'dosage_instructions': dosageInstructions,
          if (duration != null) 'duration': duration,
          if (expiryDate != null) 'expiry_date': expiryDate.toIso8601String(),
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Prescription.fromJson(response.data);
      }

      return null;
    } catch (e) {
      Logger.error('Error creating prescription', 'PrescriptionService', e);
      rethrow;
    }
  }

  // Update prescription (doctor only)
  Future<bool> updatePrescription(
    String id, {
    List<Medicine>? medicines,
    String? notes,
    String? dosageInstructions,
    String? duration,
    DateTime? expiryDate,
    bool? isActive,
  }) async {
    try {
      final response = await _apiService.put(
        '${AppConfig.getPrescriptionsEndpoint}/$id',
        data: {
          if (medicines != null)
            'medicines': medicines.map((m) => m.toJson()).toList(),
          if (notes != null) 'notes': notes,
          if (dosageInstructions != null)
            'dosage_instructions': dosageInstructions,
          if (duration != null) 'duration': duration,
          if (expiryDate != null) 'expiry_date': expiryDate.toIso8601String(),
          if (isActive != null) 'is_active': isActive,
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error updating prescription', 'PrescriptionService', e);
      rethrow;
    }
  }

  // Delete prescription
  Future<bool> deletePrescription(String id) async {
    try {
      final response =
          await _apiService.delete('${AppConfig.getPrescriptionsEndpoint}/$id');

      return response.statusCode == 200;
    } catch (e) {
      Logger.error('Error deleting prescription', 'PrescriptionService', e);
      rethrow;
    }
  }

  // Download prescription as PDF
  Future<List<int>?> downloadPrescriptionPDF(String id) async {
    try {
      final response = await _apiService.get(
        '${AppConfig.getPrescriptionsEndpoint}/$id/download',
        options: _ApiServiceOptions(
          responseType: ResponseType.bytes,
        ),
      );

      if (response.statusCode == 200) {
        return response.data;
      }

      return null;
    } catch (e) {
      Logger.error(
          'Error downloading prescription PDF', 'PrescriptionService', e);
      return null;
    }
  }

  // Get all medicines
  Future<List<Medicine>> getMedicines({
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final response = await _apiService.get(
        '/medicine',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map
            ? response.data['medicines'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Medicine.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      Logger.error('Error getting medicines', 'PrescriptionService', e);
      return [];
    }
  }

  // Search medicines
  Future<List<Medicine>> searchMedicines(String query) async {
    try {
      final response = await _apiService.get(
        '/medicine/search',
        queryParameters: {'q': query},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data is Map
            ? response.data['medicines'] ?? response.data['data'] ?? []
            : response.data;
        return data.map((json) => Medicine.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      Logger.error('Error searching medicines', 'PrescriptionService', e);
      return [];
    }
  }

  // Add medicine (admin/doctor only)
  Future<Medicine?> addMedicine({
    required String name,
    String? dosage,
    String? unit,
    String? description,
    double? price,
  }) async {
    try {
      final response = await _apiService.post(
        '/medicine',
        data: {
          'name': name,
          if (dosage != null) 'dosage': dosage,
          if (unit != null) 'unit': unit,
          if (description != null) 'description': description,
          if (price != null) 'price': price,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Medicine.fromJson(response.data);
      }

      return null;
    } catch (e) {
      Logger.error('Error adding medicine', 'PrescriptionService', e);
      rethrow;
    }
  }
}

// Helper class for Response Type
class _ApiServiceOptions {
  final ResponseType responseType;

  _ApiServiceOptions({required this.responseType});
}

enum ResponseType {
  json,
  bytes,
  stream,
  plain,
}
