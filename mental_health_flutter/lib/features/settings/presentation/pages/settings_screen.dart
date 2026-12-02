import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Settings', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          _buildSectionTitle('Preferences'),
          _buildSwitchTile(
            'Push Notifications',
            Icons.notifications_active_outlined,
            _notificationsEnabled,
            (val) => setState(() => _notificationsEnabled = val),
          ),
          _buildSwitchTile(
            'Dark Mode',
            Icons.dark_mode_outlined,
            _darkModeEnabled,
            (val) => setState(() => _darkModeEnabled = val),
          ),
          const SizedBox(height: 16),
          _buildSectionTitle('Support & Legal'),
          _buildActionTile('Help Center', Icons.help_outline),
          _buildActionTile('Terms of Service', Icons.description_outlined),
          _buildActionTile('Privacy Policy', Icons.privacy_tip_outlined),
          const SizedBox(height: 32),
          _buildActionTile('Delete Account', Icons.delete_outline, isDestructive: true),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
      ),
    );
  }

  Widget _buildSwitchTile(String title, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Container(
      color: Colors.white,
      child: SwitchListTile(
        title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
        secondary: Icon(icon, color: AppTheme.primaryColor),
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildActionTile(String title, IconData icon, {bool isDestructive = false}) {
    return Container(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: isDestructive ? AppTheme.errorColor : AppTheme.textSecondary),
        title: Text(
          title,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
            color: isDestructive ? AppTheme.errorColor : AppTheme.textPrimary,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
        onTap: () {},
      ),
    );
  }
}
