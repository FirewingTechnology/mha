import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'chat_with_psychiatrist_screen.dart';

class PsychiatristsScreen extends StatefulWidget {
  const PsychiatristsScreen({super.key});

  @override
  State<PsychiatristsScreen> createState() => _PsychiatristsScreenState();
}

class _PsychiatristsScreenState extends State<PsychiatristsScreen>
    with SingleTickerProviderStateMixin {
  static const _primary = Color(0xFFFF6B35);
  static const _green = Color(0xFF27AE60);
  static const _bg = Color(0xFFF7F8FC);
  static const _textDark = Color(0xFF1A2340);
  static const _textMid = Color(0xFF5A6B7A);

  late TabController _tabController;
  String _searchQuery = '';
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'Online', 'Depression', 'Anxiety', 'Trauma', 'Relationship'];

  final List<Map<String, dynamic>> _psychiatrists = [
    {
      'name': 'Dr. Aryan Sharma', 'role': 'Psychiatrist', 'specialty': 'Depression & Anxiety',
      'rating': 4.9, 'sessions': 320, 'experience': '8 yrs', 'price': 500,
      'isOnline': true, 'color': Color(0xFFFF6B35), 'icon': Icons.psychology,
      'languages': ['English', 'Hindi'], 'tags': ['Depression', 'Anxiety'],
    },
    {
      'name': 'Dr. Priya Kapoor', 'role': 'Psychiatrist', 'specialty': 'Trauma & PTSD',
      'rating': 4.8, 'sessions': 215, 'experience': '6 yrs', 'price': 500,
      'isOnline': true, 'color': Color(0xFF9B59B6), 'icon': Icons.psychology,
      'languages': ['English', 'Hindi', 'Punjabi'], 'tags': ['Trauma', 'PTSD'],
    },
    {
      'name': 'Dr. Rahul Mehta', 'role': 'Psychiatrist', 'specialty': 'OCD & Phobias',
      'rating': 4.7, 'sessions': 178, 'experience': '5 yrs', 'price': 400,
      'isOnline': false, 'color': Color(0xFF2980B9), 'icon': Icons.psychology,
      'languages': ['English', 'Gujarati'], 'tags': ['Anxiety', 'OCD'],
    },
    {
      'name': 'Dr. Sneha Roy', 'role': 'Psychiatrist', 'specialty': 'Bipolar & Mood Disorders',
      'rating': 4.9, 'sessions': 412, 'experience': '12 yrs', 'price': 600,
      'isOnline': true, 'color': Color(0xFF27AE60), 'icon': Icons.psychology,
      'languages': ['English', 'Bengali'], 'tags': ['Depression', 'Bipolar'],
    },
  ];

  final List<Map<String, dynamic>> _counsellors = [
    {
      'name': 'Ms. Ananya Singh', 'role': 'Counsellor', 'specialty': 'Relationship & Family',
      'rating': 4.8, 'sessions': 290, 'experience': '7 yrs', 'price': 350,
      'isOnline': true, 'color': Color(0xFFE91E8C), 'icon': Icons.self_improvement,
      'languages': ['English', 'Hindi'], 'tags': ['Relationship', 'Family'],
    },
    {
      'name': 'Mr. Karan Gupta', 'role': 'Counsellor', 'specialty': 'Career & Life Stress',
      'rating': 4.6, 'sessions': 145, 'experience': '4 yrs', 'price': 300,
      'isOnline': false, 'color': Color(0xFF16A085), 'icon': Icons.self_improvement,
      'languages': ['English', 'Hindi'], 'tags': ['Anxiety', 'Stress'],
    },
    {
      'name': 'Ms. Ria Verma', 'role': 'Counsellor', 'specialty': 'Grief & Loss',
      'rating': 4.7, 'sessions': 198, 'experience': '5 yrs', 'price': 350,
      'isOnline': true, 'color': Color(0xFFE67E22), 'icon': Icons.self_improvement,
      'languages': ['English', 'Marathi'], 'tags': ['Grief', 'Trauma'],
    },
    {
      'name': 'Mr. Dev Nair', 'role': 'Counsellor', 'specialty': 'Addiction Recovery',
      'rating': 4.5, 'sessions': 132, 'experience': '6 yrs', 'price': 300,
      'isOnline': true, 'color': Color(0xFF8E44AD), 'icon': Icons.self_improvement,
      'languages': ['English', 'Malayalam'], 'tags': ['Addiction', 'Anxiety'],
    },
  ];

  final List<Map<String, dynamic>> _buddies = [
    {
      'name': 'Aisha M.', 'role': 'Peer Buddy', 'specialty': 'Anxiety Support',
      'rating': 4.9, 'sessions': 87, 'experience': '2 yrs', 'price': 150,
      'isOnline': true, 'color': Color(0xFFFF6B35), 'icon': Icons.favorite,
      'languages': ['English', 'Hindi'], 'tags': ['Anxiety', 'Social Anxiety'],
    },
    {
      'name': 'Rohan K.', 'role': 'Peer Buddy', 'specialty': 'Depression Recovery',
      'rating': 4.7, 'sessions': 65, 'experience': '1 yr', 'price': 150,
      'isOnline': true, 'color': Color(0xFF27AE60), 'icon': Icons.favorite,
      'languages': ['English', 'Hindi'], 'tags': ['Depression', 'Stress'],
    },
    {
      'name': 'Meera P.', 'role': 'Peer Buddy', 'specialty': 'Social Anxiety',
      'rating': 4.8, 'sessions': 102, 'experience': '2 yrs', 'price': 150,
      'isOnline': false, 'color': Color(0xFF9B59B6), 'icon': Icons.favorite,
      'languages': ['English', 'Tamil'], 'tags': ['Anxiety', 'Depression'],
    },
    {
      'name': 'Jay S.', 'role': 'Peer Buddy', 'specialty': 'Stress Management',
      'rating': 4.6, 'sessions': 74, 'experience': '1 yr', 'price': 100,
      'isOnline': true, 'color': Color(0xFF2980B9), 'icon': Icons.favorite,
      'languages': ['English', 'Gujarati'], 'tags': ['Stress', 'Anxiety'],
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filtered(List<Map<String, dynamic>> list) {
    return list.where((h) {
      final matchSearch = _searchQuery.isEmpty ||
          (h['name'] as String).toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (h['specialty'] as String).toLowerCase().contains(_searchQuery.toLowerCase());
      final matchFilter = _selectedFilter == 'All' ||
          _selectedFilter == 'Online' && (h['isOnline'] as bool) ||
          (h['tags'] as List<String>).any((t) => t.contains(_selectedFilter));
      return matchSearch && matchFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            automaticallyImplyLeading: false,
            pinned: true,
            floating: false,
            expandedHeight: 220,
            backgroundColor: _primary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text('Find Help', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
            actions: [
              IconButton(icon: const Icon(Icons.tune_rounded, color: Colors.white), onPressed: () {}),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      const SizedBox(height: 56),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Container(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                          child: TextField(
                            onChanged: (v) => setState(() => _searchQuery = v),
                            style: GoogleFonts.inter(fontSize: 14, color: _textDark),
                            decoration: InputDecoration(
                              hintText: 'Search by name or specialty...',
                              hintStyle: GoogleFonts.inter(fontSize: 13, color: _textMid),
                              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFAAAAAA)),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ),
                      // Filter chips
                      SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filters.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final sel = _selectedFilter == _filters[i];
                            return GestureDetector(
                              onTap: () => setState(() => _selectedFilter = _filters[i]),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: sel ? Colors.white : Colors.white24,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(_filters[i], style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? _primary : Colors.white)),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              labelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold),
              unselectedLabelStyle: GoogleFonts.inter(fontSize: 13),
              tabs: const [
                Tab(text: 'Psychiatrist'),
                Tab(text: 'Counsellor'),
                Tab(text: 'Buddy'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildList(_filtered(_psychiatrists)),
            _buildList(_filtered(_counsellors)),
            _buildList(_filtered(_buddies)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> helpers) {
    if (helpers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off_rounded, size: 60, color: Color(0xFFCCCCCC)),
            const SizedBox(height: 12),
            Text('No matches found', style: GoogleFonts.inter(fontSize: 15, color: _textMid)),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: helpers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _buildHelperCard(helpers[i]),
    );
  }

  Widget _buildHelperCard(Map<String, dynamic> h) {
    final color = h['color'] as Color;
    final isOnline = h['isOnline'] as bool;
    final tags = h['tags'] as List<String>;
    final langs = h['languages'] as List<String>;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: color.withValues(alpha: 0.15),
                      child: Icon(h['icon'] as IconData, color: color, size: 30),
                    ),
                    if (isOnline)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: _green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(h['name'] as String, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(color: isOnline ? _green.withValues(alpha: 0.1) : const Color(0xFFF2F2F2), borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              children: [
                                Container(width: 6, height: 6, decoration: BoxDecoration(color: isOnline ? _green : Colors.grey, shape: BoxShape.circle)),
                                const SizedBox(width: 3),
                                Text(isOnline ? 'Online' : 'Offline', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.bold, color: isOnline ? _green : Colors.grey)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(h['specialty'] as String, style: GoogleFonts.inter(fontSize: 12, color: _textMid)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, size: 14, color: Color(0xFFFFC107)),
                          const SizedBox(width: 2),
                          Text('${h['rating']}', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: _textDark)),
                          Text(' · ${h['sessions']} sessions · ${h['experience']}', style: GoogleFonts.inter(fontSize: 11, color: _textMid)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Tags row
            Row(
              children: [
                ...tags.take(2).map((t) => Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(t, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
                )),
                const Spacer(),
                const Icon(Icons.language_rounded, size: 13, color: Color(0xFFAAAAAA)),
                const SizedBox(width: 4),
                Text(langs.take(2).join(', '), style: GoogleFonts.inter(fontSize: 10, color: _textMid)),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('₹${h['price']}/session', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _textDark)),
                const Spacer(),
                // Chat button
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatWithPsychiatristScreen(
                        psychiatristName: h['name'] as String,
                        specialty: h['specialty'] as String,
                        psychiatristImage: (h['name'] as String).split(' ').map((w) => w[0]).take(2).join(),
                      ),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded, size: 14, color: color),
                        const SizedBox(width: 4),
                        Text('Chat', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Book button
                ElevatedButton(
                  onPressed: () => _showBookingSheet(h),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  child: Text('Book', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showBookingSheet(Map<String, dynamic> h) {
    final color = h['color'] as Color;
    final slots = ['9:00 AM', '10:00 AM', '11:30 AM', '2:00 PM', '3:30 PM', '5:00 PM'];
    final types = ['Video Call', 'Audio Call', 'Chat'];
    int selectedSlot = 0;
    int selectedType = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) => DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, ctrl) => SingleChildScrollView(
            controller: ctrl,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFEEEEEE), borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(radius: 24, backgroundColor: color.withValues(alpha: 0.15), child: Icon(h['icon'] as IconData, color: color, size: 22)),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h['name'] as String, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: _textDark)),
                        Text(h['specialty'] as String, style: GoogleFonts.inter(fontSize: 12, color: _textMid)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Session Type', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
                const SizedBox(height: 10),
                Row(
                  children: List.generate(types.length, (i) {
                    final icons = [Icons.videocam_rounded, Icons.call_rounded, Icons.chat_bubble_rounded];
                    final sel = selectedType == i;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setModal(() => selectedType = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: EdgeInsets.only(right: i < types.length - 1 ? 8 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: sel ? color : const Color(0xFFF5F6FA),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: sel ? color : Colors.transparent),
                          ),
                          child: Column(
                            children: [
                              Icon(icons[i], color: sel ? Colors.white : _textMid, size: 20),
                              const SizedBox(height: 4),
                              Text(types[i], style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: sel ? Colors.white : _textMid)),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                Text('Pick a Slot — Today', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _textDark)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(slots.length, (i) {
                    final sel = selectedSlot == i;
                    return GestureDetector(
                      onTap: () => setModal(() => selectedSlot = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: sel ? color : const Color(0xFFF5F6FA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: sel ? color : const Color(0xFFDDE2ED)),
                        ),
                        child: Text(slots[i], style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: sel ? Colors.white : _textMid)),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total', style: GoogleFonts.inter(fontSize: 12, color: _textMid)),
                        Text('₹${h['price']}', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: _textDark)),
                      ],
                    ),
                    SizedBox(
                      width: 180,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Session booked with ${h['name']}!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                              backgroundColor: _green,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: Text('Confirm Booking', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
