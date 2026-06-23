import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  Future<void> _launchAdminWeb(BuildContext context) async {
    final String adminUrl = const String.fromEnvironment('ADMIN_WEB_URL', defaultValue: 'https://admin.mentalhealth.app');
    final Uri url = Uri.parse(adminUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch Web Admin portal')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      appBar: AppBar(
        title: Text('MHA Admin', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        backgroundColor: ThemeConfig.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.admin_panel_settings_rounded, size: 80, color: ThemeConfig.primaryColor),
              const SizedBox(height: 24),
              Text(
                'Admin Portal is Web-Only',
                style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'The system administration interface has been moved to the Web Portal for enhanced security and functionality. Please use a desktop browser for administrative tasks.',
                style: GoogleFonts.inter(fontSize: 16, color: ThemeConfig.textSecondary, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => _launchAdminWeb(context),
                icon: const Icon(Icons.open_in_browser),
                label: const Text('Open Web Admin'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ThemeConfig.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
