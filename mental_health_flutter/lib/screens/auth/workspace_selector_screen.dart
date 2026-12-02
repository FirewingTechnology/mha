import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/nivara_theme.dart';
import '../../core/widgets/global_animated_background.dart';
import '../../providers/auth_provider.dart';
import '../../core/router/patient_shell.dart';
import '../provider/provider_shell.dart';
import '../admin/admin_shell.dart';

class WorkspaceSelectorScreen extends StatelessWidget {
  final List<String> roles;
  const WorkspaceSelectorScreen({super.key, required this.roles});

  static const _roleConfig = <String, _RoleInfo>{
    'patient': _RoleInfo('Patient', Icons.person_rounded, NivaraTheme.softTeal),
    'user': _RoleInfo('Patient', Icons.person_rounded, NivaraTheme.softTeal),
    'psychiatrist': _RoleInfo(
        'Psychiatrist', Icons.local_hospital_rounded, NivaraTheme.healingOrange),
    'counselor':
        _RoleInfo('Counselor / Therapist', Icons.self_improvement_rounded, Color(0xFF7E57C2)),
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
      destination = const AdminShell();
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
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const GlobalAnimatedBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,\n$firstName! 👋',
                    style: GoogleFonts.outfit(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: NivaraTheme.textDarkCharcoal,
                      height: 1.2,
                    ),
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
                  const SizedBox(height: 12),
                  Text(
                    'You have multiple workspaces.\nChoose one to continue.',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      color: NivaraTheme.textSecondary,
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
                  const SizedBox(height: 40),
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
                              NivaraTheme.healingOrange,
                            );
                        return _WorkspaceCard(
                          info: info,
                          onTap: () => _enterWorkspace(context, role),
                        ).animate().fadeIn(delay: Duration(milliseconds: 300 + (i * 100))).slideY(begin: 0.1, end: 0, curve: Curves.easeOut);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'You can switch workspaces anytime from Profile → Switch Workspace',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: NivaraTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ).animate().fadeIn(delay: 600.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkspaceCard extends StatefulWidget {
  final _RoleInfo info;
  final VoidCallback onTap;
  const _WorkspaceCard({required this.info, required this.onTap});

  @override
  State<_WorkspaceCard> createState() => _WorkspaceCardState();
}

class _WorkspaceCardState extends State<_WorkspaceCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.identity()..scale(_isPressed ? 0.98 : 1.0),
        padding: const EdgeInsets.all(20),
        decoration: NivaraTheme.glassDecoration.copyWith(
          color: Colors.white.withOpacity(_isPressed ? 0.8 : 0.6),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: widget.info.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(widget.info.icon, color: widget.info.color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                widget.info.label,
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: NivaraTheme.textDarkCharcoal,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 18, color: NivaraTheme.textSecondary),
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
