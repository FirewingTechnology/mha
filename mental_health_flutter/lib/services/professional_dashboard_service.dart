// lib/services/professional_dashboard_service.dart
/// Service for professional dashboard features
/// Handles all professional portal functionality while hiding salary/commission info

import 'package:mental_health_app/models/user_model.dart';
import 'package:mental_health_app/config/professional_roles_config.dart';
import 'package:mental_health_app/config/app_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProfessionalDashboardService {
  static const String baseUrl = AppConfig.baseUrl;

  /// Get professional dashboard data (without salary/commission info)
  static Future<Map<String, dynamic>> getDashboardData(String professionalId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/professional/dashboard/$professionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // IMPORTANT: Remove any salary/commission data from response
        _sanitizeSalaryInfo(data);
        
        return data;
      }
      return {};
    } catch (e) {
      print('Error fetching dashboard: $e');
      return {};
    }
  }

  /// Get professional's wallet balance (visible to them)
  static Future<double> getWalletBalance(String professionalId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/wallet/balance'),
        headers: {'X-User-ID': professionalId},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['balance'] ?? 0).toDouble();
      }
      return 0.0;
    } catch (e) {
      print('Error fetching wallet: $e');
      return 0.0;
    }
  }

  /// Get professional's appointments/sessions
  static Future<List<Map<String, dynamic>>> getAppointments(String professionalId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/professional/appointments/$professionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['appointments'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error fetching appointments: $e');
      return [];
    }
  }

  /// Get professional's ratings and reviews
  static Future<Map<String, dynamic>> getRatingsAndReviews(String professionalId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/professional/reviews/$professionalId'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {'rating': 0.0, 'reviews': [], 'totalReviews': 0};
    } catch (e) {
      print('Error fetching reviews: $e');
      return {};
    }
  }

  /// Get prescription history (only for psychiatrist)
  static Future<List<Map<String, dynamic>>> getPrescriptionHistory(
    String professionalId,
    String role,
  ) async {
    try {
      // Only psychiatrist can access prescription history
      if (role.toLowerCase() != 'psychiatrist') {
        return [];
      }

      final response = await http.get(
        Uri.parse('$baseUrl/prescriptions/professional/$professionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['prescriptions'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error fetching prescriptions: $e');
      return [];
    }
  }

  /// Get session history
  static Future<List<Map<String, dynamic>>> getSessionHistory(String professionalId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/professional/sessions/$professionalId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['sessions'] ?? []);
      }
      return [];
    } catch (e) {
      print('Error fetching sessions: $e');
      return [];
    }
  }

  /// Update professional availability
  static Future<bool> updateAvailability(String professionalId, bool isAvailable) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/professional/availability/$professionalId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'isAvailable': isAvailable}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating availability: $e');
      return false;
    }
  }

  /// Update consultation rates (only admin/superadmin can change globally, 
  /// professionals can see but not modify)
  static Future<Map<String, dynamic>> getConsultationRates(
    String professionalId,
    String role,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/consultation-rates/$role/$professionalId'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      
      // Return default rates if not found
      return _getDefaultRates(role);
    } catch (e) {
      print('Error fetching rates: $e');
      return _getDefaultRates(role);
    }
  }

  /// ADMIN ONLY: Set consultation rates for a professional
  /// Only superadmin/admin can modify rates
  static Future<bool> setConsultationRates(
    String professionalRole,
    Map<String, double> rates,
    String adminToken,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/consultation-rates/$professionalRole/set'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $adminToken',
        },
        body: jsonEncode(rates),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error setting rates: $e');
      return false;
    }
  }

  /// Private: Remove salary/commission info from dashboard data
  static void _sanitizeSalaryInfo(Map<String, dynamic> data) {
    // Remove any salary-related fields
    data.remove('salary');
    data.remove('monthlySalary');
    data.remove('baseSalary');
    
    // Remove any commission-related fields
    data.remove('commission');
    data.remove('commissionPercentage');
    data.remove('monthlyCommission');
    data.remove('totalEarnings');
    data.remove('earnings');
    
    // Remove any payment/income tracking that might relate to salary
    data.remove('monthlyIncome');
    data.remove('totalIncome');
    data.remove('payments');
    
    // Keep wallet (visible to professionals)
    // Don't remove: 'wallet', 'balance', 'walletBalance'
  }

  /// Get default rates for a role
  static Map<String, dynamic> _getDefaultRates(String role) {
    final config = ProfessionalRolesConfig.getRole(role);
    if (config == null) {
      return {};
    }
    
    return {
      'voiceCallRate': config.voiceCallRateDefault,
      'videoCallRate': config.videoCallRateDefault,
      'role': role,
    };
  }

  /// Get dashboard UI data based on professional type
  static Map<String, dynamic> getDashboardUIConfig(String professionalType) {
    final role = ProfessionalRolesConfig.getRole(professionalType);
    
    return {
      'showPrescriptionSection': role?.canPrescribe ?? false,
      'showConsultationRates': true, // All professionals see their rates
      'showWalletSection': true, // All professionals see wallet
      'showSessionHistory': true,
      'showAvailabilityToggle': true,
      'showReviews': true,
      'hideSalaryInfo': true, // Never show salary
      'hideCommissionInfo': true, // Never show commission
      'roleDisplayName': role?.displayName ?? 'Professional',
      'roleDescription': role?.description ?? '',
      'roleIcon': role?.icon ?? '👤',
    };
  }
}
