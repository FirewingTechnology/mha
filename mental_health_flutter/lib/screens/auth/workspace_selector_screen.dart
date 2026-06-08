import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../patient/patient_shell.dart';
import '../provider/provider_shell.dart';

class WorkspaceSelectorScreen extends StatelessWidget {
  final List<String> roles;
  const WorkspaceSelectorScreen({super.key, required this.roles});

  static const _roleConfig = <String, _RoleInfo>{
    'patient': _RoleInfo('Patient', Icons.person_rounded, Color(0xFF4ECB71)),
    'user': _RoleInfo('Patient', Icons.person_rounded, Color(0xFF4ECB71)),
    'psychiatrist': _RoleInfo(
        'Psychiatrist', Icons.local_hospital_rounded, Color(0xFFFF6B35)),
    'counselor':
        _RoleInfo('Counselor / Therapist', Icons.self_improvement_rounded, Color(0xFF7B68EE)),
    'mentor': _RoleInfo('Life Mentor', Icons.emoji_nature_rounded, Color(0xFF00B4D8)),
    'business_coach': _RoleInfo('Business Coach', Icons.business_center_rounded, Color(0xFFFFB300)),
    'buddy': _RoleInfo('Peer Buddy', Icons.handshake_rounded, Color(0xFFE91E63)),
    'admin': _RoleInfo('Admin', Icons.admin_panel_settings_rounded, Color(0xFF1A1A1A)),
  };

  void _enterWorkspace(BuildContext context, String role) {
    Widget destination;
    if (role == 'patient' || role == 'user') {
      destination = const PatientShell();
    } else if (role == 'admin') {
      destination = const PatientShell(); // Placeholder until AdminShell built
    } else {
      destination = ProviderShell(role: role.toLowerCase());
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => destination),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final name = auth.currentUser?.fullName ?? 'there';
    final firstName = name.split(' ').first;

    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back,\n$firstName! 👋',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: ThemeConfig.textPrimary,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You have multiple workspaces.\nChoose one to continue.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: ThemeConfig.textSecondary,
                ),
              ),
              const SizedBox(height: 36),
              Expanded(
                child: ListView.separated(
                  itemCount: roles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (ctx, i) {
                    final role = roles[i];
                    final info =
                        _roleConfig[role] ?? const _RoleInfo(
                          'Professional',
                          Icons.work_rounded,
                          Color(0xFFFF6B35),
                        );
                    return _WorkspaceCard(
                      info: info,
                      onTap: () => _enterWorkspace(context, role),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'You can switch workspaces anytime from Profile → Switch Workspace',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: ThemeConfig.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkspaceCard extends StatelessWidget {
  final _RoleInfo info;
  final VoidCallback onTap;
  const _WorkspaceCard({required this.info, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ThemeConfig.borderColor),
          boxShadow: ThemeConfig.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: info.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(info.icon, color: info.color, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                info.label,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ThemeConfig.textPrimary,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: ThemeConfig.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _RoleInfo {
  final String label;
  final IconData icon;
  final Color color;
  const _RoleInfo(this.label, this.icon, this.color);
}
