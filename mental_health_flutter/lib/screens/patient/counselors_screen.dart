import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../models/user_model.dart';
import '../../services/appointment_service.dart';
import '../../widgets/doctor_card.dart';

class CounselorsScreen extends StatefulWidget {
  const CounselorsScreen({super.key});

  @override
  State<CounselorsScreen> createState() => _CounselorsScreenState();
}

class _CounselorsScreenState extends State<CounselorsScreen> {
  late AppointmentService _appointmentService;
  
  // Data
  List<Counselor> _counselors = [];
  List<String> _specializations = [];
  
  // Loading & Pagination
  bool _isLoading = false;
  int _currentPage = 1;
  int _totalPages = 1;
  final int _itemsPerPage = 9;
  
  // Filters
  final TextEditingController _searchController = TextEditingController();
  String _selectedSpecialization = 'All';
  
  @override
  void initState() {
    super.initState();
    _appointmentService = AppointmentService();
    _loadSpecializations();
    _loadCounselors();
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  Future<void> _loadSpecializations() async {
    try {
      _specializations = ['All', 'Psychologist', 'Clinical Therapist', 'Life Coach', 'Counselor'];
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading specializations: $e')),
      );
    }
  }
  
  Future<void> _loadCounselors() async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);
    
    try {
      // Build query parameters
      final params = <String, dynamic>{
        'limit': _itemsPerPage,
        'page': _currentPage,
        'sort': 'createdAt',
        'order': 'desc',
      };
      
      if (_searchController.text.isNotEmpty) {
        params['query'] = _searchController.text;
      }
      
      if (_selectedSpecialization != 'All') {
        params['specialization'] = _selectedSpecialization;
      }
      
      final response = await _appointmentService.getCounselorsWithFilters(params);
      
      if (mounted) {
        setState(() {
          _counselors = response['counselors'] ?? [];
          _totalPages = response['totalPages'] ?? 1;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading counselors: $e')),
        );
      }
    }
  }
  
  void _onSearchChanged(String value) {
    _currentPage = 1;
    _loadCounselors();
  }
  
  void _onSpecializationChanged(String? value) {
    if (value != null) {
      setState(() => _selectedSpecialization = value);
      _currentPage = 1;
      _loadCounselors();
    }
  }
  
  void _goToPage(int page) {
    if (page >= 1 && page <= _totalPages) {
      setState(() => _currentPage = page);
      _loadCounselors();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Counselors'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: ThemeConfig.textPrimary,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Input
              TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search counselors by name...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              
              // Filters Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Specialization Filter
                    Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: DropdownButton<String>(
                        value: _selectedSpecialization,
                        items: _specializations.map((spec) {
                          return DropdownMenuItem(
                            value: spec,
                            child: Text(spec),
                          );
                        }).toList(),
                        onChanged: _onSpecializationChanged,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Loading State
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_counselors.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.person_off,
                          size: 64,
                          color: ThemeConfig.textSecondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No counselors found',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your filters',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: ThemeConfig.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                // Counselors Grid (2 columns on mobile, 3 on tablet)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _counselors.length,
                  itemBuilder: (context, index) {
                    final counselor = _counselors[index];
                    // Convert Counselor to Doctor for display
                    final fakeDoctor = Doctor(
                      userId: counselor.userId,
                      user: counselor.user,
                      specialization: counselor.specialization,
                      yearsOfExperience: counselor.yearsOfExperience,
                      consultationFee: counselor.consultationFee,
                      rating: counselor.rating,
                      totalReviews: counselor.totalReviews,
                    );
                    return DoctorCard(professional: fakeDoctor);
                  },
                ),
              
              if (_counselors.isNotEmpty) ...[
                const SizedBox(height: 24),
                // Pagination
                _buildPaginationControl(),
              ],
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildPaginationControl() {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Previous Button
              if (_currentPage > 1)
                ElevatedButton(
                  onPressed: () => _goToPage(_currentPage - 1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeConfig.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: const Text('Previous'),
                )
              else
                ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeConfig.borderColor,
                    foregroundColor: ThemeConfig.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: const Text('Previous'),
                ),
              
              const SizedBox(width: 16),
              
              // Page Numbers
              ..._buildPageNumbers(),
              
              const SizedBox(width: 16),
              
              // Next Button
              if (_currentPage < _totalPages)
                ElevatedButton(
                  onPressed: () => _goToPage(_currentPage + 1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeConfig.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: const Text('Next'),
                )
              else
                ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeConfig.borderColor,
                    foregroundColor: ThemeConfig.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: const Text('Next'),
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  List<Widget> _buildPageNumbers() {
    final pageButtons = <Widget>[];
    
    // Show first page
    if (_currentPage > 2) {
      pageButtons.add(
        ElevatedButton(
          onPressed: () => _goToPage(1),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: ThemeConfig.primaryColor,
            side: const BorderSide(color: ThemeConfig.borderColor),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          ),
          child: const Text('1'),
        ),
      );
    }
    
    // Show ellipsis if needed
    if (_currentPage > 3) {
      pageButtons.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('...', style: Theme.of(context).textTheme.bodyMedium),
        ),
      );
    }
    
    // Show pages around current
    for (int i = (_currentPage - 1).clamp(1, _totalPages);
         i <= (_currentPage + 1).clamp(1, _totalPages);
         i++) {
      pageButtons.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ElevatedButton(
            onPressed: i == _currentPage ? null : () => _goToPage(i),
            style: ElevatedButton.styleFrom(
              backgroundColor: i == _currentPage 
                  ? ThemeConfig.primaryColor 
                  : Colors.white,
              foregroundColor: i == _currentPage 
                  ? Colors.white 
                  : ThemeConfig.primaryColor,
              side: BorderSide(
                color: i == _currentPage 
                    ? ThemeConfig.primaryColor 
                    : ThemeConfig.borderColor,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            child: Text('$i'),
          ),
        ),
      );
    }
    
    // Show ellipsis if needed
    if (_currentPage < _totalPages - 2) {
      pageButtons.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('...', style: Theme.of(context).textTheme.bodyMedium),
        ),
      );
    }
    
    // Show last page
    if (_currentPage < _totalPages - 1) {
      pageButtons.add(
        ElevatedButton(
          onPressed: () => _goToPage(_totalPages),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: ThemeConfig.primaryColor,
            side: const BorderSide(color: ThemeConfig.borderColor),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          ),
          child: Text('$_totalPages'),
        ),
      );
    }
    
    return pageButtons;
  }
}
