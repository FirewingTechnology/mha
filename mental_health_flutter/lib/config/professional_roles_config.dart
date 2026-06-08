// lib/config/professional_roles_config.dart
/// Configuration for professional roles in the Mental Health App
library;


class ProfessionalRoleConfig {
  final String id;
  final String displayName;
  final String description;
  final String icon;
  final bool canPrescribe;
  final double voiceCallRateDefault;
  final double videoCallRateDefault;

  const ProfessionalRoleConfig({
    required this.id,
    required this.displayName,
    required this.description,
    required this.icon,
    required this.canPrescribe,
    required this.voiceCallRateDefault,
    required this.videoCallRateDefault,
  });
}

class ProfessionalRolesConfig {
  static const Map<String, ProfessionalRoleConfig> _roles = {
    'psychiatrist': ProfessionalRoleConfig(
      id: 'psychiatrist',
      displayName: 'Psychiatrist',
      description: 'Licensed psychiatrist who can diagnose and prescribe medication',
      icon: '🧠',
      canPrescribe: true,
      voiceCallRateDefault: 800.0,
      videoCallRateDefault: 1000.0,
    ),
    'counselor': ProfessionalRoleConfig(
      id: 'counselor',
      displayName: 'Counselor',
      description: 'Licensed counselor providing therapy and mental health support',
      icon: '💬',
      canPrescribe: false,
      voiceCallRateDefault: 500.0,
      videoCallRateDefault: 600.0,
    ),
    'mentor': ProfessionalRoleConfig(
      id: 'mentor',
      displayName: 'Mentor',
      description: 'Life mentor providing guidance and personal development support',
      icon: '🌟',
      canPrescribe: false,
      voiceCallRateDefault: 300.0,
      videoCallRateDefault: 400.0,
    ),
    'business_coach': ProfessionalRoleConfig(
      id: 'business_coach',
      displayName: 'Business Coach',
      description: 'Business coach for professional and entrepreneurial guidance',
      icon: '💼',
      canPrescribe: false,
      voiceCallRateDefault: 600.0,
      videoCallRateDefault: 700.0,
    ),
    'buddy': ProfessionalRoleConfig(
      id: 'buddy',
      displayName: 'Buddy',
      description: 'Peer support buddy for emotional companionship',
      icon: '🤝',
      canPrescribe: false,
      voiceCallRateDefault: 200.0,
      videoCallRateDefault: 250.0,
    ),
  };

  /// Get role config by role ID (case-insensitive)
  static ProfessionalRoleConfig? getRole(String roleId) {
    return _roles[roleId.toLowerCase()];
  }

  /// Get display name for a role
  static String getRoleDisplayName(String roleId) {
    return _roles[roleId.toLowerCase()]?.displayName ?? 'Professional';
  }

  /// Get icon for a role
  static String getRoleIcon(String roleId) {
    return _roles[roleId.toLowerCase()]?.icon ?? '👤';
  }

  /// Get all role configs
  static List<ProfessionalRoleConfig> getAllRoles() {
    return _roles.values.toList();
  }

  /// Check if a role can prescribe
  static bool canPrescribe(String roleId) {
    return _roles[roleId.toLowerCase()]?.canPrescribe ?? false;
  }
}
