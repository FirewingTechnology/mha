import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme_config.dart';
import '../../config/naming_config.dart';

class DoctorSpecialtiesScreen extends StatefulWidget {
  const DoctorSpecialtiesScreen({super.key});

  @override
  State<DoctorSpecialtiesScreen> createState() =>
      _DoctorSpecialtiesScreenState();
}

class _DoctorSpecialtiesScreenState extends State<DoctorSpecialtiesScreen> {
  int _selectedSpecialty = 0;

  final List<SpecialtyData> specialties = [
    SpecialtyData(
      name: NamingConfig.breakupDivorce,
      icon: Icons.favorite_border,
      color: const Color(0xFFE6746F),
      description: 'Expert support for relationship challenges',
      doctorCount: 12,
    ),
    SpecialtyData(
      name: NamingConfig.workStress,
      icon: Icons.work,
      color: const Color(0xFF2F8F9D),
      description: 'Manage work pressure and career stress',
      doctorCount: 8,
    ),
    SpecialtyData(
      name: NamingConfig.familyProblem,
      icon: Icons.groups,
      color: const Color(0xFFB8A9C9),
      description: 'Navigate family relationships',
      doctorCount: 15,
    ),
    SpecialtyData(
      name: NamingConfig.wentOut,
      icon: Icons.self_improvement,
      color: const Color(0xFFE6B566),
      description: 'Personal growth and development',
      doctorCount: 10,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      appBar: AppBar(
        title: Text(
          '${NamingConfig.roleDoctor}s',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ThemeConfig.textPrimary,
          ),
        ),
        elevation: 0,
        backgroundColor: ThemeConfig.surfaceColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          color: ThemeConfig.textPrimary,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Specialty Icons Grid
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Specialty',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ThemeConfig.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.1,
                    ),
                    itemCount: specialties.length,
                    itemBuilder: (context, index) {
                      final specialty = specialties[index];
                      final isSelected = _selectedSpecialty == index;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSpecialty = index;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? specialty.color
                                  : ThemeConfig.borderColor,
                              width: isSelected ? 2.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? specialty.color.withValues(alpha: 0.2)
                                    : Colors.black.withValues(alpha: 0.05),
                                blurRadius: isSelected ? 12 : 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: specialty.color.withValues(
                                      alpha: isSelected ? 0.15 : 0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  specialty.icon,
                                  color: specialty.color,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  specialty.name,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: ThemeConfig.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${specialty.doctorCount} ${NamingConfig.roleDoctor}s',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: ThemeConfig.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Doctor List for Selected Specialty
            if (_selectedSpecialty >= 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${specialties[_selectedSpecialty].name}',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: ThemeConfig.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      specialties[_selectedSpecialty].description,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: ThemeConfig.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount:
                          specialties[_selectedSpecialty].doctorCount,
                      itemBuilder: (context, index) {
                        return _buildDoctorCard(
                          index,
                          specialties[_selectedSpecialty],
                        );
                      },
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(int index, SpecialtyData specialty) {
    final acceptTime = '2-3 mins';
    final isOnline = index % 3 != 0; // 2 out of 3 are online

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeConfig.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Doctor Avatar
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: specialty.color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: specialty.color,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.person,
                  color: specialty.color,
                  size: 32,
                ),
              ),
              // Online indicator
              if (isOnline)
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),

          // Doctor Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dr. Professional ${index + 1}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: ThemeConfig.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  specialty.name,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: ThemeConfig.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      size: 14,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '4.${8 + (index % 2)} (${120 + index * 5} reviews)',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: ThemeConfig.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isOnline
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isOnline ? 'Available now' : acceptTime,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isOnline
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFFE65100),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Action Buttons
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Chat Button
              IconButton(
                onPressed: () => _showActionSheet(context, 'Chat'),
                icon: const Icon(Icons.chat_bubble_outline),
                color: ThemeConfig.primaryColor,
                iconSize: 24,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 40,
                  minHeight: 40,
                ),
              ),
              // Call Button
              IconButton(
                onPressed: () => _showActionSheet(context, 'Call'),
                icon: const Icon(Icons.call),
                color: specialty.color,
                iconSize: 24,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 40,
                  minHeight: 40,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showActionSheet(BuildContext context, String action) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Start $action with ${NamingConfig.roleDoctor}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: ThemeConfig.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeConfig.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Proceed',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: ThemeConfig.primaryColor),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: ThemeConfig.primaryColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SpecialtyData {
  final String name;
  final IconData icon;
  final Color color;
  final String description;
  final int doctorCount;

  SpecialtyData({
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
    required this.doctorCount,
  });
}
