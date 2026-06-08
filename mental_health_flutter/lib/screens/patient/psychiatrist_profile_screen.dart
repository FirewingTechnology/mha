import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

import '../../models/user_model.dart';
import '../../models/appointment_model.dart';
import '../../models/payment_model.dart';
import '../../services/appointment_service.dart';
import 'package:intl/intl.dart';

class PsychiatristProfileScreen extends StatefulWidget {
  final Psychiatrist psychiatrist;
  const PsychiatristProfileScreen({super.key, required this.psychiatrist});

  @override
  State<PsychiatristProfileScreen> createState() => _PsychiatristProfileScreenState();
}

class _PsychiatristProfileScreenState extends State<PsychiatristProfileScreen> {
  final AppointmentService _appointmentService = AppointmentService();

  List<Review> reviews = [];
  bool isLoadingReviews = true;
  DateTime selectedDate = DateTime.now().add(Duration(days: 1));
  String selectedTimeSlot = '';
  bool isBooking = false;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      // TODO: Implement getReviewsByPsychiatrist in ReviewService
      // For now, using mock data
      setState(() {
        reviews = [
          Review(
            id: '1',
            psychiatristId: widget.psychiatrist.id,
            patientName: 'Priya Sharma',
            rating: 5,
            comment: 'Very professional and empathetic. Great experience!',
            createdAt: DateTime.now().subtract(Duration(days: 30)),
          ),
          Review(
            id: '2',
            psychiatristId: widget.psychiatrist.id,
            patientName: 'Rajesh Kumar',
            rating: 4,
            comment: 'Good consultation, helpful advice.',
            createdAt: DateTime.now().subtract(Duration(days: 45)),
          ),
          Review(
            id: '3',
            psychiatristId: widget.psychiatrist.id,
            patientName: 'Anita Verma',
            rating: 5,
            comment: 'Excellent psychiatrist, very patient and understanding.',
            createdAt: DateTime.now().subtract(Duration(days: 60)),
          ),
        ];
        isLoadingReviews = false;
      });
    } catch (e) {
      debugPrint('Error loading reviews: $e');
      setState(() => isLoadingReviews = false);
    }
  }

  Future<void> _bookAppointment() async {
    if (selectedTimeSlot.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a time slot')),
      );
      return;
    }

    try {
      setState(() => isBooking = true);

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.currentUser?.id ?? '';

      if (currentUserId.isEmpty) {
        throw Exception('User not logged in');
      }

      await _appointmentService.createAppointment(
        patientId: currentUserId,
        doctorId: widget.psychiatrist.id,
        scheduledAt: selectedDate,
        reason: 'Psychiatrist Consultation',
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Appointment booked successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error booking appointment: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => isBooking = false);
    }
  }

  void _showBookingBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Book Appointment',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            // Date Picker
            Text(
              'Select Date',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 30)),
                  );
                  if (date != null) {
                    setState(() => selectedDate = date);
                  }
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('MMM dd, yyyy').format(selectedDate)),
                    Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            // Time Slot Picker
            Text(
              'Select Time',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                '9:00 AM',
                '10:00 AM',
                '11:00 AM',
                '2:00 PM',
                '3:00 PM',
                '4:00 PM',
              ]
                  .map((time) {
                    final isSelected = selectedTimeSlot == time;
                    return FilterChip(
                      label: Text(time),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() => selectedTimeSlot = time);
                      },
                    );
                  })
                  .toList(),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isBooking ? null : _bookAppointment,
                child: isBooking
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text('Confirm Booking'),
              ),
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
          'Psychiatrist Profile',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Psychiatrist Header
            Container(
              color: Colors.white,
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  // Profile Image
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[300],
                      image: widget.psychiatrist.profileImage != null
                          ? DecorationImage(
                              image: NetworkImage(widget.psychiatrist.profileImage!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: widget.psychiatrist.profileImage == null
                        ? Icon(Icons.person, size: 60, color: Colors.grey[600])
                        : null,
                  ),
                  SizedBox(height: 16),
                  // Name
                  Text(
                    widget.psychiatrist.name,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  // Specialization
                  Text(
                    widget.psychiatrist.specialization ?? 'Psychiatrist',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 12),
                  // Rating
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 20),
                      SizedBox(width: 4),
                      Text(
                        '${widget.psychiatrist.rating ?? 0}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        ' (${widget.psychiatrist.reviewCount ?? 0} reviews)',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            // Info Cards
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.work,
                      title: 'Experience',
                      value: '${widget.psychiatrist.experience ?? 0}+ years',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.currency_rupee,
                      title: 'Fee',
                      value: '₹${widget.psychiatrist.consultationFee ?? 500}',
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoCard(
                      icon: Icons.schedule,
                      title: 'Status',
                      value: (widget.psychiatrist.availability ?? 'Available').toString(),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            // About Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.psychiatrist.bio ??
                          'Dedicated to providing compassionate and professional mental health care.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            // Reviews Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Patient Reviews',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  if (isLoadingReviews)
                    Center(child: CircularProgressIndicator())
                  else if (reviews.isEmpty)
                    Text('No reviews yet')
                  else
                    Column(
                      children: reviews.map((review) {
                        return Container(
                          margin: EdgeInsets.only(bottom: 12),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    review.patientName ?? 'Anonymous',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: List.generate(
                                      5,
                                      (index) => Icon(
                                        Icons.star,
                                        size: 14,
                                        color: index < review.rating
                                            ? Colors.amber
                                            : Colors.grey[300],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Text(
                                review.comment ?? '',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[700],
                                  height: 1.5,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                DateFormat('MMM dd, yyyy')
                                    .format(review.createdAt ?? DateTime.now()),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showBookingBottomSheet,
        label: Text('Book Appointment'),
        icon: Icon(Icons.calendar_today),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.blue),
          SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
