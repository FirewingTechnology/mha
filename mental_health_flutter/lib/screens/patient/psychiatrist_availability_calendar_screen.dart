import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/theme_config.dart';
import '../../services/appointment_service.dart';
import '../../models/appointment_model.dart';
class PsychiatristAvailabilityCalendarScreen extends StatefulWidget {
  final String psychiatristId;
  final String psychiatristName;

  const PsychiatristAvailabilityCalendarScreen({
    super.key,
    required this.psychiatristId,
    required this.psychiatristName,
  });

  @override
  State<PsychiatristAvailabilityCalendarScreen> createState() =>
      _PsychiatristAvailabilityCalendarScreenState();
}

class _PsychiatristAvailabilityCalendarScreenState
    extends State<PsychiatristAvailabilityCalendarScreen> {
  final AppointmentService _appointmentService = AppointmentService();

  DateTime _currentMonth = DateTime.now();
  late DateTime _selectedDate;
  List<DoctorAvailability> _availability = [];
  bool _isLoading = true;
  Map<DateTime, List<String>> _slotsMap = {};

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    try {
      setState(() => _isLoading = true);

      final availability =
          await _appointmentService.getPsychiatristAvailability(widget.psychiatristId);

      // Parse availability into slots map
      Map<DateTime, List<String>> slotsMap = {};
      
      final dayMap = {
        'monday': 1, 'tuesday': 2, 'wednesday': 3, 'thursday': 4,
        'friday': 5, 'saturday': 6, 'sunday': 7
      };
      
      for (var slot in availability) {
        if (!slot.isAvailable) continue;
        
        int? weekday = dayMap[slot.dayOfWeek.toLowerCase()];
        if (weekday == null) continue;
        
        DateTime now = DateTime.now();
        for (int i = 0; i < 60; i++) {
          DateTime date = now.add(Duration(days: i));
          if (date.weekday == weekday) {
            DateTime key = DateTime(date.year, date.month, date.day);
            slotsMap.putIfAbsent(key, () => []);
            String timeSlot = '${slot.startTime} - ${slot.endTime}';
            if (!slotsMap[key]!.contains(timeSlot)) {
              slotsMap[key]!.add(timeSlot);
            }
          }
        }
      }

      setState(() {
        _availability = availability;
        _slotsMap = slotsMap;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading availability: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load availability: $e')),
        );
      }
    }
  }

  bool _hasAvailability(DateTime date) {
    DateTime key = DateTime(date.year, date.month, date.day);
    return _slotsMap.containsKey(key) && _slotsMap[key]!.isNotEmpty;
  }

  List<String> _getSlots(DateTime date) {
    DateTime key = DateTime(date.year, date.month, date.day);
    return _slotsMap[key] ?? [];
  }

  List<DateTime> _getDaysInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    return List.generate(
      lastDay.day,
      (i) => DateTime(month.year, month.month, i + 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Availability',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.psychiatristName,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month Navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('MMMM yyyy').format(_currentMonth),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.chevron_left),
                            onPressed: () {
                              setState(() {
                                _currentMonth = DateTime(
                                  _currentMonth.year,
                                  _currentMonth.month - 1,
                                );
                              });
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.chevron_right),
                            onPressed: () {
                              setState(() {
                                _currentMonth = DateTime(
                                  _currentMonth.year,
                                  _currentMonth.month + 1,
                                );
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  // Calendar Grid
                  _buildCalendarGrid(),
                  SizedBox(height: 24),

                  // Selected Date Time Slots
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available Slots',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      _buildTimeSlots(),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildCalendarGrid() {
    final days = _getDaysInMonth(_currentMonth);
    final firstDayOfWeek = DateTime(_currentMonth.year, _currentMonth.month, 1).weekday;

    // Adjust for Monday-based week (1 = Monday, 7 = Sunday)
    final startOffset = firstDayOfWeek - 1;

    return Column(
      children: [
        // Weekday headers
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
              .map((day) => SizedBox(
                    width: 45,
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        SizedBox(height: 8),

        // Calendar days
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.2,
          ),
          itemCount: startOffset + days.length,
          itemBuilder: (context, index) {
            if (index < startOffset) {
              return SizedBox();
            }

            final dayIndex = index - startOffset;
            final date = days[dayIndex];
            final isSelected = date.year == _selectedDate.year &&
                date.month == _selectedDate.month &&
                date.day == _selectedDate.day;
            final hasAvailability = _hasAvailability(date);
            final isPastDate = date.isBefore(DateTime.now());

            return GestureDetector(
              onTap: isPastDate ? null : () {
                setState(() => _selectedDate = date);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? ThemeConfig.primaryColor
                      : hasAvailability
                          ? ThemeConfig.primaryColor.withValues(alpha: 0.1)
                          : Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? ThemeConfig.primaryColor
                        : hasAvailability
                            ? ThemeConfig.primaryColor
                            : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : isPastDate
                                ? Colors.grey
                                : Colors.black87,
                      ),
                    ),
                    if (hasAvailability && !isPastDate)
                      Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : ThemeConfig.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTimeSlots() {
    final slots = _getSlots(_selectedDate);
    final dateStr = DateFormat('MMM d, yyyy').format(_selectedDate);

    if (slots.isEmpty) {
      return Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange, width: 1),
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.orange),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No Slots Available',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'on $dateStr',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ThemeConfig.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today, size: 16, color: ThemeConfig.primaryColor),
              SizedBox(width: 8),
              Text(
                dateStr,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: ThemeConfig.primaryColor,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.5,
          ),
          itemCount: slots.length,
          itemBuilder: (context, index) {
            final slot = slots[index];
            return GestureDetector(
              onTap: () {
                // Show booking confirmation
                _showBookingDialog(slot);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: ThemeConfig.primaryColor, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.schedule, size: 16, color: ThemeConfig.primaryColor),
                      SizedBox(height: 4),
                      Text(
                        slot,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ThemeConfig.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            // Show all slots for the day
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${slots.length} slots available')),
            );
          },
          icon: Icon(Icons.info),
          label: Text('${slots.length} slots available'),
          style: ElevatedButton.styleFrom(
            backgroundColor: ThemeConfig.primaryColor,
            minimumSize: Size(double.infinity, 48),
          ),
        ),
      ],
    );
  }

  void _showBookingDialog(String timeSlot) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Booking'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Psychiatrist: ${widget.psychiatristName}'),
            SizedBox(height: 8),
            Text('Date: ${DateFormat('MMM d, yyyy').format(_selectedDate)}'),
            SizedBox(height: 8),
            Text('Time: $timeSlot'),
            SizedBox(height: 12),
            Text(
              'Consultation Charges: ₹500',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Appointment booked successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text('Book Appointment'),
          ),
        ],
      ),
    );
  }
}
