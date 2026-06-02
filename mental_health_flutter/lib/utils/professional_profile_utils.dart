// lib/utils/professional_profile_utils.dart
/// Utility functions for managing professional profile visibility and privacy
import 'package:mental_health_app/models/user_model.dart';
import 'package:mental_health_app/config/professional_roles_config.dart';
import 'package:mental_health_app/providers/auth_provider.dart';

class ProfessionalProfileUtils {
  /// Get safe professional profile (with contact details hidden if needed)
  static Professional getSafeProfile(
    Professional professional, {
    required String? currentUserId,
    required String? currentUserRole,
  }) {
    // If user is viewing their own profile or is admin, show full details
    final isOwnProfile = currentUserId == professional.userId;
    final isAdmin = currentUserRole == 'admin' || currentUserRole == 'superadmin';
    
    if (isOwnProfile || isAdmin) {
      return professional; // Show full profile
    }
    
    // For other users, hide contact details
    return professional.getPublicProfile();
  }

  /// Check if current user can view prescription history
  /// Only psychiatrist can view their own prescriptions
  /// Patients can view their prescriptions from psychiatrists
  static bool canViewPrescriptionHistory(
    Professional professional,
    String? currentUserId,
    String? currentUserRole,
  ) {
    final isOwnProfile = currentUserId == professional.userId;
    final isPrescriber = professional.canPrescribe;
    
    // Psychiatrist can view their own prescription data
    if (isOwnProfile && isPrescriber) {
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
  /// Own sessions visible to professional, patients can see their own sessions
  static bool canViewSessionHistory(
    Professional professional,
    String? currentUserId,
    String? currentUserRole,
  ) {
    final isOwnProfile = currentUserId == professional.userId;
    final isAdmin = currentUserRole == 'admin' || currentUserRole == 'superadmin';
    
    // Professional can view their own sessions
    if (isOwnProfile) {
      return true;
    }
    
    // Admin can view all
    if (isAdmin) {
      return true;
    }
    
    // Patients can view sessions they participated in
    // (determined by checking appointments/session records)
    return false;
  }

  /// Format professional card display (hides sensitive info)
  static Map<String, dynamic> getProfileCardData(
    Professional professional, {
    required String? currentUserId,
    required String? currentUserRole,
  }) {
    final safeProfile = getSafeProfile(
      professional,
      currentUserId: currentUserId,
      currentUserRole: currentUserRole,
    );
    
    return {
      'name': safeProfile.user?.fullName ?? 'Unknown',
      'type': safeProfile.typeDisplayName,
      'icon': ProfessionalRolesConfig.getRoleIcon(safeProfile.professionalType),
      'bio': safeProfile.bio ?? 'No bio available',
      'experience': safeProfile.yearsOfExperience != null 
          ? '${safeProfile.yearsOfExperience} years' 
          : 'Experience not specified',
      'rating': safeProfile.rating ?? 0.0,
      'reviews': safeProfile.totalReviews ?? 0,
      'available': safeProfile.isAvailable ?? false,
      'voiceRate': safeProfile.voiceCallRate,
      'videoRate': safeProfile.videoCallRate,
      'canPrescribe': safeProfile.canPrescribe,
      'email': safeProfile.user?.email ?? '',
      'phone': '', // HIDDEN
      'qualifications': safeProfile.qualifications,
      'specialization': safeProfile.specialization,
      'createdAt': safeProfile.createdAt,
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
      'hasName': professional.user?.fullName?.isNotEmpty ?? false,
      'hasSpecialization': professional.specialization?.isNotEmpty ?? false,
      'hasQualifications': professional.qualifications?.isNotEmpty ?? false,
      'hasBio': professional.bio?.isNotEmpty ?? false,
      'hasRates': (professional.voiceCallRate ?? 0) > 0 && (professional.videoCallRate ?? 0) > 0,
      'isActive': professional.isAvailable ?? false,
    };
  }

  /// Get profile completion percentage
  static double getProfileCompletionPercentage(Professional professional) {
    final validation = validateProfileCompletion(professional);
    final completedFields = validation.values.where((v) => v).length;
    return (completedFields / validation.length) * 100;
  }
}
