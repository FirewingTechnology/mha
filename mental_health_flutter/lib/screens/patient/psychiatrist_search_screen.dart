import 'package:flutter/material.dart';
import 'package:mental_health_flutter/models/models.dart';
import 'package:mental_health_flutter/services/services.dart';
import 'package:logger/logger.dart';

class PsychiatristSearchScreen extends StatefulWidget {
  final Department? department;

  const PsychiatristSearchScreen({
    Key? key,
    this.department,
  }) : super(key: key);

  @override
  State<PsychiatristSearchScreen> createState() => _PsychiatristSearchScreenState();
}

class _PsychiatristSearchScreenState extends State<PsychiatristSearchScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  final DepartmentService _departmentService = DepartmentService();
  final Logger _logger = Logger();

  List<Psychiatrist> allPsychiatrists = [];
  List<Psychiatrist> filteredPsychiatrists = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';

  // Problem Categories
  final List<String> problemCategories = [
    'Love Problems',
    'Marriage Problems',
    'Breakup Problems',
    'Divorce Problems',
    'Business Problems',
    'Career Issues',
    'Depression',
    'Anxiety',
    'Relationship Issues',
    'Family Problems',
  ];

  // Filters
  String? selectedProblemCategory;
  String? selectedStatus; // online, emergency, offline

  @override
  void initState() {
    super.initState();
    _loadPsychiatrists();
  }

  Future<void> _loadPsychiatrists() async {
    try {
      setState(() => isLoading = true);
      
      List<Psychiatrist> psychiatrists;
      if (widget.department != null) {
        // Load psychiatrists from specific department
        psychiatrists =
            await _departmentService.getPsychiatristsByDepartment(widget.department!.id);
      } else {
        // Load all psychiatrists
        psychiatrists = await _appointmentService.getPsychiatrists();
      }

      setState(() {
        allPsychiatrists = psychiatrists;
        _applyFilters();
        isLoading = false;
      });
    } catch (e) {
      _logger.e('Error loading psychiatrists: $e');
      setState(() {
        errorMessage = 'Failed to load psychiatrists: $e';
        isLoading = false;
      });
    }
  }

  void _applyFilters() {
    var filtered = List<Psychiatrist>.from(allPsychiatrists);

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

    // Problem Category filter
    if (selectedProblemCategory != null) {
      filtered = filtered
          .where((d) => (d.problemTypes ?? []).contains(selectedProblemCategory))
          .toList();
    }

    // Status filter
    if (selectedStatus != null) {
      filtered = filtered
          .where((d) {
            String status = d.availability ?? 'offline';
            if (selectedStatus == 'online') return status == 'available';
            if (selectedStatus == 'emergency') return status == 'emergency';
            if (selectedStatus == 'offline') return status == 'offline' || status == 'busy';
            return true;
          })
          .toList();
    }

    // Default sort by name
    filtered.sort((a, b) => a.name.compareTo(b.name));

    setState(() {
      filteredPsychiatrists = filtered;
    });
  }

  void _filterPsychiatrists(String query) {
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
            // Problem Category Filter
            Text(
              'Problem Category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: problemCategories.map((category) {
                final isSelected = selectedProblemCategory == category;
                return FilterChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    Navigator.pop(context);
                    setState(() {
                      selectedProblemCategory = selected ? category : null;
                      _applyFilters();
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 20),
            // Status Filter
            Text(
              'Availability Status',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: Text('Online'),
                  selected: selectedStatus == 'online',
                  onSelected: (selected) {
                    Navigator.pop(context);
                    setState(() {
                      selectedStatus = selected ? 'online' : null;
                      _applyFilters();
                    });
                  },
                ),
                FilterChip(
                  label: Text('Emergency'),
                  selected: selectedStatus == 'emergency',
                  onSelected: (selected) {
                    Navigator.pop(context);
                    setState(() {
                      selectedStatus = selected ? 'emergency' : null;
                      _applyFilters();
                    });
                  },
                ),
                FilterChip(
                  label: Text('Offline'),
                  selected: selectedStatus == 'offline',
                  onSelected: (selected) {
                    Navigator.pop(context);
                    setState(() {
                      selectedStatus = selected ? 'offline' : null;
                      _applyFilters();
                    });
                  },
                ),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Apply Filters'),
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
          widget.department?.name ?? 'Psychiatrists',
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
              onChanged: _filterPsychiatrists,
              decoration: InputDecoration(
                hintText: 'Search psychiatrists...',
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
          // Category Filter - Circular Chips
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: problemCategories.map((category) {
                  final isSelected = selectedProblemCategory == category;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedProblemCategory = isSelected ? null : category;
                        _applyFilters();
                      });
                    },
                    child: Container(
                      margin: EdgeInsets.only(right: 12),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? Color(0xFFFF6B35) : Colors.grey[200],
                        border: Border.all(
                          color: isSelected ? Color(0xFFFF6B35) : Colors.grey[300]!,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        category.split(' ')[0],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          SizedBox(height: 12),
          // Active Filters Display
          if (selectedProblemCategory != null || selectedStatus != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  if (selectedProblemCategory != null)
                    Chip(
                      label: Text(selectedProblemCategory!),
                      onDeleted: () {
                        setState(() {
                          selectedProblemCategory = null;
                          _applyFilters();
                        });
                      },
                    ),
                  if (selectedStatus != null)
                    Chip(
                      label: Text(selectedStatus!.toUpperCase()),
                      onDeleted: () {
                        setState(() {
                          selectedStatus = null;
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
                              onPressed: _loadPsychiatrists,
                              child: Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : filteredPsychiatrists.isEmpty
                        ? Center(
                            child: Text('No psychiatrists found'),
                          )
                        : GridView.builder(
                            padding: EdgeInsets.all(16),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 0.85,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 20,
                            ),
                            itemCount: filteredPsychiatrists.length,
                            itemBuilder: (_, index) =>
                                _buildCircularPsychiatristCard(filteredPsychiatrists[index]),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildPsychiatristCard(Psychiatrist psychiatrist) {
    // Determine status
    String status = psychiatrist.availability ?? 'offline';
    Color statusColor = Colors.grey; // offline
    String statusLabel = 'Offline';
    IconData statusIcon = Icons.circle;

    if (status == 'available') {
      statusColor = Colors.green;
      statusLabel = 'Online';
    } else if (status == 'emergency') {
      statusColor = Colors.red;
      statusLabel = 'Emergency';
    } else if (status == 'busy') {
      statusColor = Colors.orange;
      statusLabel = 'Busy';
    }

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar with Status Indicator
                Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[300],
                        image: psychiatrist.profileImage != null
                            ? DecorationImage(
                                image: NetworkImage(psychiatrist.profileImage!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: psychiatrist.profileImage == null
                          ? Icon(
                              Icons.person,
                              size: 40,
                              color: Colors.grey[600],
                            )
                          : null,
                    ),
                    // Status Badge
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: statusColor,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          statusIcon,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 16),
                // Psychiatrist Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              psychiatrist.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(
                              statusLabel,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
                            ),
                            backgroundColor: statusColor,
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        psychiatrist.specialization ?? 'Psychiatrist',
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
                            '${psychiatrist.rating ?? 0} (${psychiatrist.reviewCount ?? 0} reviews)',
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
            // Psychiatrist Details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Text(
                      '${psychiatrist.experience ?? 0}+',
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
                      '₹${psychiatrist.consultationFee ?? 500}',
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
                      statusLabel,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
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

  Widget _buildCircularPsychiatristCard(Psychiatrist psychiatrist) {
    // Determine status
    String status = psychiatrist.availability ?? 'offline';
    Color statusColor = Colors.grey; // offline

    if (status == 'available') {
      statusColor = Colors.green;
    } else if (status == 'emergency') {
      statusColor = Colors.red;
    } else if (status == 'busy') {
      statusColor = Colors.orange;
    }

    return GestureDetector(
      onTap: () {
        // Navigate to psychiatrist profile or book appointment
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${psychiatrist.name} selected')),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Circular Avatar with Status Indicator
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[300],
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                  image: psychiatrist.profileImage != null
                      ? DecorationImage(
                          image: NetworkImage(psychiatrist.profileImage!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: psychiatrist.profileImage == null
                    ? Icon(Icons.person, size: 50, color: Colors.grey[600])
                    : null,
              ),
              // Status Indicator Dot
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor,
                  border: Border.all(color: Colors.white, width: 3),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          // Name
          Text(
            psychiatrist.name,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 4),
          // Specialization
          Text(
            psychiatrist.specialization ?? 'Psychiatrist',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 4),
          // Experience
          Text(
            '${psychiatrist.experience ?? 0} yrs',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 8),
          // Fee
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Color(0xFFFF6B35).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '₹${psychiatrist.consultationFee?.toStringAsFixed(0) ?? '500'}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF6B35),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
