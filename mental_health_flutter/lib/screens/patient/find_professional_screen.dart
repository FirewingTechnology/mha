import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/theme_config.dart';
import '../../config/app_config.dart';
import 'appointment_booking_screen.dart';

// Model for a professional card in the discovery view
class _Professional {
  final String id;
  final String name;
  final String role;
  final String specialization;
  final double rating;
  final int reviewCount;
  final int experience;
  final double fee;
  final bool isAvailable;
  final String? profileImage;

  const _Professional({
    required this.id,
    required this.name,
    required this.role,
    required this.specialization,
    required this.rating,
    required this.reviewCount,
    required this.experience,
    required this.fee,
    required this.isAvailable,
    this.profileImage,
  });
}

class FindProfessionalScreen extends StatefulWidget {
  final String? initialCategory;
  const FindProfessionalScreen({super.key, this.initialCategory});

  @override
  State<FindProfessionalScreen> createState() =>
      _FindProfessionalScreenState();
}

class _FindProfessionalScreenState extends State<FindProfessionalScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'Rating';
  bool _showAvailableOnly = false;
  bool _isLoading = true;

  final List<String> _categories = [
    'All',
    'Psychiatrist',
    'Counselor',
    'Mentor',
    'Business Coach',
    'Buddy',
  ];

  final List<String> _sortOptions = ['Rating', 'Experience', 'Fee'];

  // Placeholder data — replaced by actual API call in production
  List<_Professional> _professionals = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) {
      _selectedCategory = widget.initialCategory!;
    }
    _searchCtrl.addListener(() {
      setState(() => _searchQuery = _searchCtrl.text);
    });
    _loadProfessionals();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfessionals() async {
    setState(() => _isLoading = true);
    try {
      List<_Professional> loadedProfessionals = [];

      // Fetch Psychiatrists
      if (_selectedCategory == 'All' || _selectedCategory == 'Psychiatrist') {
        final psychRes = await http.get(Uri.parse('${AppConfig.apiUrl}${AppConfig.getPsychiatristsEndpoint}'));
        if (psychRes.statusCode == 200) {
          final data = json.decode(psychRes.body);
          final items = data['data'] ?? [];
          loadedProfessionals.addAll((items as List).map((json) => _Professional(
                id: json['doctorId'] ?? json['_id'] ?? '1',
                name: 'Dr. ${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
                role: 'Psychiatrist',
                specialization: _parseSpecialization(json['specialization']),
                rating: (json['rating'] ?? 5.0).toDouble(),
                reviewCount: json['reviewCount'] ?? 0,
                experience: json['experienceYears'] ?? 5,
                fee: (json['consultationFee'] ?? 1000).toDouble(),
                isAvailable: json['isAvailable'] ?? true,
                profileImage: json['profilePhoto'],
              )));
        }
      }

      // Fetch Counselors
      if (_selectedCategory == 'All' || _selectedCategory == 'Counselor') {
        final counsRes = await http.get(Uri.parse('${AppConfig.apiUrl}${AppConfig.getCounselorsEndpoint}'));
        if (counsRes.statusCode == 200) {
          final data = json.decode(counsRes.body);
          final items = data['data'] ?? [];
          loadedProfessionals.addAll((items as List).map((json) => _Professional(
                id: json['counselorId'] ?? json['_id'] ?? '1',
                name: '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim(),
                role: 'Counselor',
                specialization: _parseSpecialization(json['specialization']),
                rating: (json['rating'] ?? 5.0).toDouble(),
                reviewCount: json['reviewCount'] ?? 0,
                experience: json['experienceYears'] ?? 3,
                fee: (json['consultationFee'] ?? 800).toDouble(),
                isAvailable: json['isAvailable'] ?? true,
                profileImage: json['profilePhoto'],
              )));
        }
      }

      if (!mounted) return;
      setState(() {
        _professionals = loadedProfessionals;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading professionals: $e');
      if (mounted) {
        setState(() {
          _professionals = []; // Fallback to empty list
          _isLoading = false;
        });
      }
    }
  }

  String _parseSpecialization(dynamic spec) {
    if (spec == null) return 'General';
    if (spec is List) return spec.join(', ');
    return spec.toString();
  }


  List<_Professional> get _filtered {
    var list = _professionals;

    // Category filter
    if (_selectedCategory != 'All') {
      list = list
          .where((p) =>
              p.role.toLowerCase().contains(_selectedCategory.toLowerCase()))
          .toList();
    }

    // Text search
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.specialization.toLowerCase().contains(q) ||
              p.role.toLowerCase().contains(q))
          .toList();
    }

    // Available only
    if (_showAvailableOnly) {
      list = list.where((p) => p.isAvailable).toList();
    }

    // Sort
    switch (_sortBy) {
      case 'Rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Experience':
        list.sort((a, b) => b.experience.compareTo(a.experience));
        break;
      case 'Fee':
        list.sort((a, b) => a.fee.compareTo(b.fee));
        break;
    }

    return list;
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Find a Professional',
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Filter',
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildCategoryChips(),
          _buildResultsSummary(),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _filtered.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadProfessionals,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          itemCount: _filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (_, i) =>
                              _ProfessionalCard(
                            professional: _filtered[i],
                            onBook: () => _bookProfessional(_filtered[i]),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          hintText: 'Search by name, specialty...',
          prefixIcon:
              const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                BorderSide(color: ThemeConfig.borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                BorderSide(color: ThemeConfig.borderColor),
          ),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = _categories[i];
          final selected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedCategory = cat);
              _loadProfessionals();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? ThemeConfig.primaryColor
                    : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? ThemeConfig.primaryColor
                      : ThemeConfig.borderColor,
                ),
              ),
              child: Text(
                cat,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? Colors.white
                      : ThemeConfig.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultsSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Text(
            '${_filtered.length} professionals found',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: ThemeConfig.textSecondary,
            ),
          ),
          const Spacer(),
          if (_showAvailableOnly)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color:
                    ThemeConfig.successColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Available Now',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: ThemeConfig.successColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded,
              size: 64,
              color: ThemeConfig.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(
            'No professionals found',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: ThemeConfig.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: ThemeConfig.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              _searchCtrl.clear();
              setState(() {
                _searchQuery = '';
                _selectedCategory = 'All';
                _showAvailableOnly = false;
              });
            },
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ThemeConfig.borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Sort & Filter',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ThemeConfig.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Sort By',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ThemeConfig.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: _sortOptions.map((s) {
                  final sel = _sortBy == s;
                  return ChoiceChip(
                    label: Text(s),
                    selected: sel,
                    selectedColor: ThemeConfig.primaryColor,
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: sel ? Colors.white : ThemeConfig.textPrimary,
                    ),
                    onSelected: (_) =>
                        setSheetState(() => _sortBy = s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Available Now Only',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ThemeConfig.textPrimary,
                    ),
                  ),
                  Switch(
                    value: _showAvailableOnly,
                    activeThumbColor: ThemeConfig.primaryColor,
                    onChanged: (v) =>
                        setSheetState(() => _showAvailableOnly = v),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {});
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    'Apply Filters',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _bookProfessional(_Professional p) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AppointmentBookingScreen(
          doctorName: p.name,
          doctorFee: p.fee,
        ),
      ),
    );
  }
}

// ── Professional Card ─────────────────────────────────────────────────────────

class _ProfessionalCard extends StatelessWidget {
  final _Professional professional;
  final VoidCallback onBook;
  const _ProfessionalCard(
      {required this.professional, required this.onBook});

  static const _roleColors = <String, Color>{
    'Psychiatrist': Color(0xFFFF6B35),
    'Counselor': Color(0xFF7B68EE),
    'Mentor': Color(0xFF00B4D8),
    'Business Coach': Color(0xFFFFB300),
    'Buddy': Color(0xFF4ECB71),
  };

  Color get _roleColor =>
      _roleColors[professional.role] ?? ThemeConfig.primaryColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ThemeConfig.borderColor),
        boxShadow: ThemeConfig.cardShadow,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(
                name: professional.name,
                imageUrl: professional.profileImage,
                color: _roleColor,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      professional.name,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ThemeConfig.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _roleColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            professional.role,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: _roleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      professional.specialization,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: ThemeConfig.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Availability badge
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: professional.isAvailable
                          ? ThemeConfig.successColor
                          : ThemeConfig.textSecondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    professional.isAvailable ? 'Online' : 'Offline',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: professional.isAvailable
                          ? ThemeConfig.successColor
                          : ThemeConfig.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Stat(
                  icon: Icons.star_rounded,
                  iconColor: const Color(0xFFFFC107),
                  value:
                      '${professional.rating} (${professional.reviewCount})'),
              const SizedBox(width: 16),
              _Stat(
                  icon: Icons.timer_outlined,
                  iconColor: ThemeConfig.textSecondary,
                  value: '${professional.experience}y exp'),
              const Spacer(),
              Text(
                '₹${professional.fee.toInt()}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: ThemeConfig.primaryColor,
                ),
              ),
              Text(
                '/session',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: ThemeConfig.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: onBook,
              style: ElevatedButton.styleFrom(
                backgroundColor: professional.isAvailable
                    ? ThemeConfig.primaryColor
                    : ThemeConfig.textSecondary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                professional.isAvailable
                    ? 'Book Session'
                    : 'Join Waitlist',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final Color color;
  const _Avatar(
      {required this.name, required this.imageUrl, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.15),
        image: imageUrl != null
            ? DecorationImage(
                image: NetworkImage(imageUrl!), fit: BoxFit.cover)
            : null,
      ),
      child: imageUrl == null
          ? Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            )
          : null,
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  const _Stat(
      {required this.icon, required this.iconColor, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: ThemeConfig.textSecondary,
          ),
        ),
      ],
    );
  }
}
