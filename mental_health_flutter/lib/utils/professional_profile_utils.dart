// lib/utils/professional_profile_utils.dart
/// Utility functions for managing professional profile visibility and privacy
library;

import '../models/professional_model.dart';
import '../config/professional_roles_config.dart';

class ProfessionalProfileUtils {
  /// Get safe professional profile (with contact details hidden if needed)
  static Professional getSafeProfile(
    Professional professional, {
    required String? currentUserId,
    required String? currentUserRole,
  }) {
    // If user is admin, show full details
    final isAdmin = currentUserRole == 'admin' || currentUserRole == 'superadmin';

    if (isAdmin) {
      return professional; // Show full profile
    }

    // For other users, return as-is (contact details managed by backend)
    return professional;
  }

  /// Check if current user can view prescription history
  /// Only psychiatrist can view their own prescriptions
  /// Patients can view their prescriptions from psychiatrists
  static bool canViewPrescriptionHistory(
    Professional professional,
    String? currentUserId,
    String? currentUserRole,
  ) {
    final isPrescriber = ProfessionalRolesConfig.canPrescribe(professional.role);

    // Psychiatrist can view their own prescription data
    if (isPrescriber && currentUserId == professional.id) {
      return true;
    }

    // Admin can view all
    if (currentUserRole == 'admin' || currentUserRole == 'superadmin') {
      return true;
    }

    // Patients can view if psychiatrist shared prescriptions with them
    // This would be determined by appointments/relationship
    return false;
  }

  /// Check if current user can see session history
  static bool canViewSessionHistory(
    Professional professional,
    String? currentUserId,
    String? currentUserRole,
  ) {
    final isOwnProfile = currentUserId == professional.id;
    final isAdmin = currentUserRole == 'admin' || currentUserRole == 'superadmin';

    // Professional can view their own sessions
    if (isOwnProfile) {
      return true;
    }

    // Admin can view all
    if (isAdmin) {
      return true;
    }

    return false;
  }

  /// Format professional card display (hides sensitive info)
  static Map<String, dynamic> getProfileCardData(
    Professional professional, {
    required String? currentUserId,
    required String? currentUserRole,
  }) {
    return {
      'name': professional.name,
      'type': professional.getRoleLabel(),
      'icon': ProfessionalRolesConfig.getRoleIcon(professional.role),
      'bio': professional.bio ?? 'No bio available',
      'experience': professional.experience != null
          ? '${professional.experience} years'
          : 'Experience not specified',
      'rating': professional.rating ?? 0.0,
      'reviews': professional.reviewCount ?? 0,
      'available': professional.availability == 'available',
      'consultationFee': professional.consultationFee,
      'canPrescribe': ProfessionalRolesConfig.canPrescribe(professional.role),
      'email': professional.email,
      'phone': '', // HIDDEN
      'specialization': professional.specialization,
      'createdAt': professional.createdAt,
    };
  }

  /// Get message when professional contact details are hidden
  static String getContactHiddenMessage(String professionalType) {
    return 'Contact details are hidden for privacy. You can reach ${ProfessionalRolesConfig.getRoleDisplayName(professionalType)} through the app.';
  }

  /// Check if professional type can be hired
  static bool canHire(String professionalType) {
    final role = ProfessionalRolesConfig.getRole(professionalType);
    return role != null && role.id != 'admin' && role.id != 'superadmin';
  }

  /// Get professional description based on role
  static String getProfessionalDescription(String roleId) {
    final role = ProfessionalRolesConfig.getRole(roleId);

    if (role == null) {
      return 'Professional';
    }

    String description = role.displayName;

    if (role.canPrescribe) {
      description += ' (Can prescribe medicine)';
    }

    return description;
  }

  /// Validate if professional profile is complete
  static Map<String, bool> validateProfileCompletion(Professional professional) {
    return {
      'hasName': professional.name.isNotEmpty,
      'hasSpecialization': professional.specialization?.isNotEmpty ?? false,
      'hasBio': professional.bio?.isNotEmpty ?? false,
      'hasRates': (professional.consultationFee ?? 0) > 0,
      'isActive': professional.availability == 'available',
    };
  }

  /// Get profile completion percentage
  static double getProfileCompletionPercentage(Professional professional) {
    final validation = validateProfileCompletion(professional);
    final completedFields = validation.values.where((v) => v).length;
    return (completedFields / validation.length) * 100;
  }
}
