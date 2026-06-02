import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../services/appointment_service.dart';
import 'package:logger/logger.dart';
import 'psychiatrist_availability_calendar_screen.dart';

class AdvancedPsychiatristSearchScreen extends StatefulWidget {
  const AdvancedPsychiatristSearchScreen({super.key});

  @override
  State<AdvancedPsychiatristSearchScreen> createState() =>
      _AdvancedPsychiatristSearchScreenState();
}

class _AdvancedPsychiatristSearchScreenState extends State<AdvancedPsychiatristSearchScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  final Logger _logger = Logger();

  TextEditingController _searchController = TextEditingController();
  TextEditingController _minFeeController = TextEditingController();
  TextEditingController _maxFeeController = TextEditingController();

  List<dynamic> _psychiatrists = [];
  List<dynamic> _filteredPsychiatrists = [];
  List<String> _specializations = [];

  // Filters
  String _selectedSpecialization = 'All';
  double _minExperience = 0;
  double _maxExperience = 50;
  double _minRating = 0;
  bool _onlineOnly = false;
  bool _availableNow = false;
  String _sortBy = 'name'; // name, rating, experience, fees

  bool _isLoading = true;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _loadPsychiatrists();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minFeeController.dispose();
    _maxFeeController.dispose();
    super.dispose();
  }

  Future<void> _loadPsychiatrists() async {
    try {
      setState(() => _isLoading = true);

      final response = await _appointmentService.getPsychiatristsWithFilters({
        'limit': 100,
        'page': 1,
      });

      final psychiatrists = response['psychiatrists'] ?? [];

      // Extract specializations
      Set<String> specs = {'All'};
      for (var psy in psychiatrists) {
        if (psy['specialization'] != null) {
          specs.add(psy['specialization']);
        }
      }

      setState(() {
        _psychiatrists = psychiatrists;
        _filteredPsychiatrists = psychiatrists;
        _specializations = specs.toList();
        _isLoading = false;
      });

      _applyFilters();
    } catch (e) {
      _logger.e('Error loading psychiatrists: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load psychiatrists: $e')),
        );
      }
    }
  }

  void _applyFilters() {
    List<dynamic> filtered = List.from(_psychiatrists);

    // Search query filter
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered
          .where((psy) =>
              (psy['name'] ?? '').toString().toLowerCase().contains(query) ||
              (psy['specialization'] ?? '').toString().toLowerCase().contains(query))
          .toList();
    }

    // Specialization filter
    if (_selectedSpecialization != 'All') {
      filtered = filtered
          .where((psy) => psy['specialization'] == _selectedSpecialization)
          .toList();
    }

    // Experience filter
    filtered = filtered
        .where((psy) {
          final exp = (psy['experience_years'] ?? 0).toDouble();
          return exp >= _minExperience && exp <= _maxExperience;
        })
        .toList();

    // Rating filter
    filtered = filtered
        .where((psy) => (psy['rating'] ?? 0).toDouble() >= _minRating)
        .toList();

    // Online filter
    if (_onlineOnly) {
      filtered = filtered
          .where((psy) => psy['consultation_type'] == 'online' || psy['consultation_type'] == 'both')
          .toList();
    }

    // Availability filter
    if (_availableNow) {
      filtered = filtered.where((psy) => psy['is_available'] == true).toList();
    }

    // Fee range filter
    if (_minFeeController.text.isNotEmpty || _maxFeeController.text.isNotEmpty) {
      final minFee = double.tryParse(_minFeeController.text) ?? 0;
      final maxFee = double.tryParse(_maxFeeController.text) ?? 10000;

      filtered = filtered
          .where((psy) {
            final fee = (psy['consultation_fee'] ?? 0).toDouble();
            return fee >= minFee && fee <= maxFee;
          })
          .toList();
    }

    // Sorting
    switch (_sortBy) {
      case 'rating':
        filtered.sort((a, b) =>
            (b['rating'] ?? 0).compareTo(a['rating'] ?? 0));
        break;
      case 'experience':
        filtered.sort((a, b) =>
            (b['experience_years'] ?? 0).compareTo(a['experience_years'] ?? 0));
        break;
      case 'fees':
        filtered.sort((a, b) =>
            (a['consultation_fee'] ?? 0).compareTo(b['consultation_fee'] ?? 0));
        break;
      case 'name':
      default:
        filtered.sort((a, b) =>
            (a['name'] ?? '').toString().compareTo(b['name'] ?? ''));
    }

    setState(() => _filteredPsychiatrists = filtered);
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _minFeeController.clear();
      _maxFeeController.clear();
      _selectedSpecialization = 'All';
      _minExperience = 0;
      _maxExperience = 50;
      _minRating = 0;
      _onlineOnly = false;
      _availableNow = false;
      _sortBy = 'name';
    });
    _applyFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Find Psychiatrist',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() => _showFilters = !_showFilters);
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(Icons.tune, color: Colors.black87),
                    SizedBox(width: 4),
                    Text(
                      'Filters',
                      style: TextStyle(color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search bar
                Padding(
                  padding: EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => _applyFilters(),
                    decoration: InputDecoration(
                      hintText: 'Search by name or specialization...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                  ),
                ),

                // Filter panel
                if (_showFilters)
                  SingleChildScrollView(
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        border: Border(
                          top: BorderSide(color: Colors.grey[300]!),
                          bottom: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Advanced Filters',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              GestureDetector(
                                onTap: _resetFilters,
                                child: Text(
                                  'Reset',
                                  style: TextStyle(
                                    color: ThemeConfig.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),

                          // Specialization
                          Text(
                            'Specialization',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedSpecialization,
                            items: _specializations
                                .map((spec) => DropdownMenuItem(
                                      value: spec,
                                      child: Text(spec),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() =>
                                  _selectedSpecialization = value ?? 'All');
                              _applyFilters();
                            },
                          ),
                          SizedBox(height: 16),

                          // Experience range
                          Text(
                            'Experience: ${_minExperience.toInt()} - ${_maxExperience.toInt()} years',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          RangeSlider(
                            min: 0,
                            max: 50,
                            divisions: 50,
                            labels: RangeLabels(
                              _minExperience.toInt().toString(),
                              _maxExperience.toInt().toString(),
                            ),
                            values:
                                RangeValues(_minExperience, _maxExperience),
                            onChanged: (RangeValues values) {
                              setState(() {
                                _minExperience = values.start;
                                _maxExperience = values.end;
                              });
                              _applyFilters();
                            },
                          ),
                          SizedBox(height: 16),

                          // Minimum rating
                          Text(
                            'Minimum Rating: ${_minRating.toStringAsFixed(1)} ⭐',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Slider(
                            min: 0,
                            max: 5,
                            divisions: 10,
                            value: _minRating,
                            onChanged: (value) {
                              setState(() => _minRating = value);
                              _applyFilters();
                            },
                          ),
                          SizedBox(height: 16),

                          // Consultation fee range
                          Text(
                            'Consultation Fee Range (₹)',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _minFeeController,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => _applyFilters(),
                                  decoration: InputDecoration(
                                    hintText: 'Min',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _maxFeeController,
                                  keyboardType: TextInputType.number,
                                  onChanged: (_) => _applyFilters(),
                                  decoration: InputDecoration(
                                    hintText: 'Max',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),

                          // Checkboxes
                          CheckboxListTile(
                            title: Text('Online Consultation Only'),
                            value: _onlineOnly,
                            onChanged: (value) {
                              setState(() => _onlineOnly = value ?? false);
                              _applyFilters();
                            },
                            contentPadding: EdgeInsets.zero,
                          ),
                          CheckboxListTile(
                            title: Text('Available Now'),
                            value: _availableNow,
                            onChanged: (value) {
                              setState(() => _availableNow = value ?? false);
                              _applyFilters();
                            },
                            contentPadding: EdgeInsets.zero,
                          ),
                          SizedBox(height: 16),

                          // Sort by
                          Text(
                            'Sort By',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: ['name', 'rating', 'experience', 'fees']
                                .map((sort) => ChoiceChip(
                                      label: Text(sort.toUpperCase()),
                                      selected: _sortBy == sort,
                                      onSelected: (_) {
                                        setState(() => _sortBy = sort);
                                        _applyFilters();
                                      },
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Results count
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text(
                    '${_filteredPsychiatrists.length} psychiatrist${_filteredPsychiatrists.length == 1 ? '' : 's'} found',
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                // Psychiatrist list
                Expanded(
                  child: _filteredPsychiatrists.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_off,
                                  size: 48, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('No psychiatrists found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  )),
                              SizedBox(height: 8),
                              Text('Try adjusting your filters',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  )),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredPsychiatrists.length,
                          itemBuilder: (_, index) =>
                              _buildPsychiatristCard(_filteredPsychiatrists[index]),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildPsychiatristCard(dynamic psychiatrist) {
    final name = psychiatrist['name'] ?? 'Unknown';
    final spec = psychiatrist['specialization'] ?? 'Psychiatrist';
    final exp = psychiatrist['experience_years'] ?? 0;
    final rating = psychiatrist['rating'] ?? 0.0;
    final fee = psychiatrist['consultation_fee'] ?? 500;
    final isAvailable = psychiatrist['is_available'] ?? false;
    final image = psychiatrist['profile_picture'];

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                CircleAvatar(
                  radius: 40,
                  backgroundImage: image != null ? NetworkImage(image) : null,
                  backgroundColor: ThemeConfig.primary.withOpacity(0.2),
                  child: image == null
                      ? Icon(Icons.person, size: 40, color: ThemeConfig.primary)
                      : null,
                ),
                SizedBox(width: 12),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Dr. $name',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isAvailable)
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Available',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        spec,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '⭐ $rating | $exp yrs exp',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '₹$fee',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: ThemeConfig.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PsychiatristAvailabilityCalendarScreen(
                                psychiatristId: psychiatrist['id'],
                                psychiatristName: name,
                              ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeConfig.primary,
                    ),
                    child: Text('View Availability'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // TODO: View psychiatrist profile
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Profile view coming soon')),
                      );
                    },
                    child: Text('Profile'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
