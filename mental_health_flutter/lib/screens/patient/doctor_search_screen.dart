import 'package:flutter/material.dart';
import 'package:mental_health_flutter/models/models.dart';
import 'package:mental_health_flutter/services/services.dart';
import 'package:logger/logger.dart';

class DoctorSearchScreen extends StatefulWidget {
  final Department? department;

  const DoctorSearchScreen({
    Key? key,
    this.department,
  }) : super(key: key);

  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  final DepartmentService _departmentService = DepartmentService();
  final Logger _logger = Logger();

  List<Doctor> allDoctors = [];
  List<Doctor> filteredDoctors = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';

  // Filters
  String? selectedRating;
  String? selectedAvailability;
  bool sortByRating = false;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    try {
      setState(() => isLoading = true);
      
      List<Doctor> doctors;
      if (widget.department != null) {
        // Load doctors from specific department
        doctors =
            await _departmentService.getDoctorsByDepartment(widget.department!.id);
      } else {
        // Load all doctors
        doctors = await _appointmentService.getDoctors();
      }

      setState(() {
        allDoctors = doctors;
        _applyFilters();
        isLoading = false;
      });
    } catch (e) {
      _logger.e('Error loading doctors: $e');
      setState(() {
        errorMessage = 'Failed to load doctors: $e';
        isLoading = false;
      });
    }
  }

  void _applyFilters() {
    var filtered = List<Doctor>.from(allDoctors);

    // Search filter
    if (searchQuery.isNotEmpty) {
      filtered = filtered
          .where((d) =>
              d.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
              (d.specialization?.toLowerCase()
                      .contains(searchQuery.toLowerCase()) ??
                  false))
          .toList();
    }

    // Rating filter
    if (selectedRating != null) {
      double minRating = double.parse(selectedRating!);
      filtered = filtered.where((d) => (d.rating ?? 0) >= minRating).toList();
    }

    // Availability filter
    if (selectedAvailability != null) {
      filtered = filtered
          .where((d) => (d.availability ?? 'available') == selectedAvailability)
          .toList();
    }

    // Sort by rating
    if (sortByRating) {
      filtered.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    } else {
      // Default sort by name
      filtered.sort((a, b) => a.name.compareTo(b.name));
    }

    setState(() {
      filteredDoctors = filtered;
    });
  }

  void _filterDoctors(String query) {
    setState(() {
      searchQuery = query;
      _applyFilters();
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Filters',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            // Rating Filter
            Text(
              'Minimum Rating',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: ['All', '4.0', '4.5', '4.8'].map((rating) {
                final isSelected = selectedRating ==
                    (rating == 'All' ? null : rating);
                return FilterChip(
                  label: Text(rating),
                  selected: isSelected,
                  onSelected: (selected) {
                    Navigator.pop(context);
                    setState(() {
                      selectedRating = rating == 'All' ? null : rating;
                      _applyFilters();
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            // Availability Filter
            Text(
              'Availability',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: ['All', 'available', 'busy'].map((status) {
                final isSelected = selectedAvailability ==
                    (status == 'All' ? null : status);
                return FilterChip(
                  label: Text(status),
                  selected: isSelected,
                  onSelected: (selected) {
                    Navigator.pop(context);
                    setState(() {
                      selectedAvailability =
                          status == 'All' ? null : status;
                      _applyFilters();
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            // Sort Option
            CheckboxListTile(
              title: Text('Sort by Rating (High to Low)'),
              value: sortByRating,
              onChanged: (value) {
                Navigator.pop(context);
                setState(() {
                  sortByRating = value ?? false;
                  _applyFilters();
                });
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          widget.department?.name ?? 'Doctors',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: Icon(Icons.tune, color: Colors.black87),
            onPressed: _showFilterBottomSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              onChanged: _filterDoctors,
              decoration: InputDecoration(
                hintText: 'Search doctors...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // Active Filters Display
          if (selectedRating != null ||
              selectedAvailability != null ||
              sortByRating)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  if (selectedRating != null)
                    Chip(
                      label: Text('Rating: ≥ $selectedRating'),
                      onDeleted: () {
                        setState(() {
                          selectedRating = null;
                          _applyFilters();
                        });
                      },
                    ),
                  if (selectedAvailability != null)
                    Chip(
                      label: Text('$selectedAvailability'),
                      onDeleted: () {
                        setState(() {
                          selectedAvailability = null;
                          _applyFilters();
                        });
                      },
                    ),
                  if (sortByRating)
                    Chip(
                      label: Text('Sorted by Rating'),
                      onDeleted: () {
                        setState(() {
                          sortByRating = false;
                          _applyFilters();
                        });
                      },
                    ),
                ],
              ),
            ),
          SizedBox(height: 12),
          // Content
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.red,
                            ),
                            SizedBox(height: 16),
                            Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.red),
                            ),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadDoctors,
                              child: Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : filteredDoctors.isEmpty
                        ? Center(
                            child: Text('No doctors found'),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(12),
                            itemCount: filteredDoctors.length,
                            itemBuilder: (_, index) =>
                                _buildDoctorCard(filteredDoctors[index]),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(Doctor doctor) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // Doctor Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[300],
                    image: doctor.profileImage != null
                        ? DecorationImage(
                            image: NetworkImage(doctor.profileImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: doctor.profileImage == null
                      ? Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.grey[600],
                        )
                      : null,
                ),
                SizedBox(width: 16),
                // Doctor Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        doctor.specialization ?? 'Specialist',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Colors.amber,
                          ),
                          SizedBox(width: 4),
                          Text(
                            '${doctor.rating ?? 0} (${doctor.reviewCount ?? 0} reviews)',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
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
            Divider(height: 1),
            SizedBox(height: 12),
            // Doctor Details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Text(
                      '${doctor.experience ?? 0}+',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Years',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.grey[300],
                ),
                Column(
                  children: [
                    Text(
                      '₹${doctor.consultationFee ?? 500}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Consultation',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.grey[300],
                ),
                Column(
                  children: [
                    Text(
                      doctor.availability ?? 'Available',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: (doctor.availability ?? 'available') == 'available'
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),
                    Text(
                      'Status',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 12),
            // Book Appointment Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Navigate to booking screen
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Booking feature coming soon')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Book Appointment',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
