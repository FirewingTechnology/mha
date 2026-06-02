import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme_config.dart';
import '../../services/appointment_service.dart';
import '../../widgets/doctor_card.dart';
import 'psychiatrists_screen.dart';
import 'counselors_screen.dart';

class ProblemTypeFilterScreen extends StatefulWidget {
  final String callType; // 'audio' or 'video'

  const ProblemTypeFilterScreen({
    super.key,
    required this.callType,
  });

  @override
  State<ProblemTypeFilterScreen> createState() => _ProblemTypeFilterScreenState();
}

class _ProblemTypeFilterScreenState extends State<ProblemTypeFilterScreen> {
  late AppointmentService _appointmentService;

  // Problem types list
  final List<Map<String, dynamic>> _problemTypes = [
    {
      'id': 'relationship',
      'name': 'Relationship Problems',
      'icon': Icons.favorite,
      'color': Color(0xFFE91E63),
    },
    {
      'id': 'breakup',
      'name': 'Breakup Problems',
      'icon': Icons.broken_image,
      'color': Color(0xFFF57C00),
    },
    {
      'id': 'business',
      'name': 'Business Problems',
      'icon': Icons.business,
      'color': Color(0xFF1976D2),
    },
    {
      'id': 'divorce',
      'name': 'Divorce Problem',
      'icon': Icons.gavel,
      'color': Color(0xFF7B1FA2),
    },
    {
      'id': 'anxiety',
      'name': 'Anxiety & Stress',
      'icon': Icons.psychology,
      'color': Color(0xFF00796B),
    },
    {
      'id': 'depression',
      'name': 'Depression',
      'icon': Icons.cloud,
      'color': Color(0xFF424242),
    },
    {
      'id': 'family',
      'name': 'Family Issues',
      'icon': Icons.groups,
      'color': Color(0xFF5E35B1),
    },
    {
      'id': 'career',
      'name': 'Career Guidance',
      'icon': Icons.work,
      'color': Color(0xFF00838F),
    },
  ];

  String? _selectedProblemType;
  bool _isLoadingProfessionals = false;
  List<dynamic> _professionals = [];

  @override
  void initState() {
    super.initState();
    _appointmentService = AppointmentService();
  }

  Future<void> _selectProblemType(String problemTypeId) async {
    setState(() {
      _selectedProblemType = problemTypeId;
      _isLoadingProfessionals = true;
    });

    try {
      // Get both psychiatrists and counselors filtered by problem type
      final params = <String, dynamic>{
        'problemType': problemTypeId,
        'limit': 100,
        'sort': 'rating',
        'order': 'desc',
      };

      // Get psychiatrists
      final psychiatristResponse = await _appointmentService.getPsychiatristsWithFilters(params);
      final counselorsResponse =
          await _appointmentService.getCounselorsWithFilters(params);

      final professionals = [
        ...?psychiatristResponse['psychiatrists'],
        ...?counselorsResponse['counselors'],
      ];

      if (mounted) {
        setState(() {
          _professionals = professionals;
          _isLoadingProfessionals = false;
        });

        // Show the professionals list in a bottom sheet
        _showProfessionalsBottomSheet();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingProfessionals = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading professionals: $e')),
        );
      }
    }
  }

  void _showProfessionalsBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.6,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Available Professionals',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_professionals.length} professionals found',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Divider(),
              // List of professionals
              Expanded(
                child: _isLoadingProfessionals
                    ? Center(child: CircularProgressIndicator())
                    : _professionals.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_off, size: 48, color: Colors.grey),
                                SizedBox(height: 16),
                                Text('No professionals available',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    )),
                              ],
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: _professionals.length,
                            itemBuilder: (context, index) {
                              final professional = _professionals[index];
                              return _buildProfessionalCard(professional);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfessionalCard(dynamic professional) {
    final name = professional['firstName'] ?? 'Unknown';
    final specialty =
        (professional['specialization'] is List && professional['specialization'].isNotEmpty)
            ? professional['specialization'][0]
            : (professional['designation'] ?? 'Professional');
    final rating = professional['rating'] ?? 0.0;
    final image = professional['profilePhoto'];
    final id = professional['_id'] ?? professional['id'];

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 40,
              backgroundImage: image != null ? NetworkImage(image) : null,
              backgroundColor: Colors.blue.withOpacity(0.2),
              child: image == null ? Icon(Icons.person, size: 40) : null,
            ),
            SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    specialty,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.star, size: 16, color: Colors.amber),
                      SizedBox(width: 4),
                      Text(
                        rating.toString(),
                        style: GoogleFonts.inter(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Call Button
            ElevatedButton(
              onPressed: () {
                // Navigate to call screen with selected professional
                Navigator.pop(context); // Close bottom sheet
                if (widget.callType == 'video') {
                  // Navigate to video call screen
                  Navigator.pushNamed(
                    context,
                    '/video-call',
                    arguments: {
                      'recipientId': id,
                      'recipientName': name,
                      'recipientImage': image,
                      'problemType': _selectedProblemType,
                    },
                  );
                } else {
                  // Navigate to audio call screen
                  Navigator.pushNamed(
                    context,
                    '/audio-call',
                    arguments: {
                      'recipientId': id,
                      'recipientName': name,
                      'recipientImage': image,
                      'problemType': _selectedProblemType,
                    },
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Icon(
                widget.callType == 'video' ? Icons.video_call : Icons.call,
                color: Colors.white,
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          '${widget.callType == 'video' ? 'Video' : 'Audio'} Call',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        elevation: 0,
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'What\'s troubling you?',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Select a problem type to find the right professional',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: 24),

              // Problem Type Grid
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1,
                ),
                itemCount: _problemTypes.length,
                itemBuilder: (context, index) {
                  final problemType = _problemTypes[index];
                  final isSelected = _selectedProblemType == problemType['id'];

                  return GestureDetector(
                    onTap: () => _selectProblemType(problemType['id']),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? problemType['color'].withOpacity(0.2)
                            : Colors.white,
                        border: Border.all(
                          color: isSelected
                              ? problemType['color']
                              : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: problemType['color'].withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                )
                              ]
                            : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: problemType['color'].withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              problemType['icon'],
                              color: problemType['color'],
                              size: 32,
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            problemType['name'],
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 24),

              // Info box
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Our professionals are experts in handling various mental health issues',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.blue[900],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
