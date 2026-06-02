import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'chat_with_psychiatrist_screen.dart';

// ─── Dummy Data Models ───────────────────────────────────────────────────────

class _ChatContact {
  final String name;
  final String role;
  final String specialty;
  final String avatar;
  final String lastMessage;
  final String lastTime;
  final int unread;
  final bool isOnline;
  final Color roleColor;

  const _ChatContact({
    required this.name,
    required this.role,
    required this.specialty,
    required this.avatar,
    required this.lastMessage,
    required this.lastTime,
    required this.unread,
    required this.isOnline,
    required this.roleColor,
  });
}

const _orange = Color(0xFFFF6B35);
const _green = Color(0xFF27AE60);
const _purple = Color(0xFF9B59B6);
const _blue = Color(0xFF2980B9);
const _bg = Color(0xFFF7F8FC);
const _textDark = Color(0xFF1A2340);
const _textMid = Color(0xFF5A6B7A);

final List<_ChatContact> _allContacts = [
  // Active chats (with history)
  _ChatContact(
    name: 'Dr. Aryan Sharma',
    role: 'Psychiatrist',
    specialty: 'Anxiety & Depression',
    avatar: 'AS',
    lastMessage: 'Please remember to take your medication on time 💊',
    lastTime: '10:32 AM',
    unread: 2,
    isOnline: true,
    roleColor: _blue,
  ),
  _ChatContact(
    name: 'Priya Mehta',
    role: 'Counsellor',
    specialty: 'Cognitive Behavioural Therapy',
    avatar: 'PM',
    lastMessage: 'Great session today! Keep up the journaling 📔',
    lastTime: 'Yesterday',
    unread: 0,
    isOnline: false,
    roleColor: _orange,
  ),
  _ChatContact(
    name: 'Aisha Khan',
    role: 'Buddy',
    specialty: 'Peer Support',
    avatar: 'AK',
    lastMessage: 'You are doing amazing! Proud of you 🌟',
    lastTime: 'Yesterday',
    unread: 1,
    isOnline: true,
    roleColor: _green,
  ),
  _ChatContact(
    name: 'Dr. Nisha Patel',
    role: 'Psychiatrist',
    specialty: 'Trauma & PTSD',
    avatar: 'NP',
    lastMessage: 'Your next session is on March 3rd at 11 AM.',
    lastTime: 'Mon',
    unread: 0,
    isOnline: false,
    roleColor: _blue,
  ),
  _ChatContact(
    name: 'Rohan Verma',
    role: 'Counsellor',
    specialty: 'Stress Management',
    avatar: 'RV',
    lastMessage: 'Try the breathing exercise I sent before bed.',
    lastTime: 'Mon',
    unread: 0,
    isOnline: true,
    roleColor: _orange,
  ),
  _ChatContact(
    name: 'Kiran Das',
    role: 'Buddy',
    specialty: 'Peer Support',
    avatar: 'KD',
    lastMessage: 'Haha yes, I felt the same way initially! 😄',
    lastTime: 'Sun',
    unread: 0,
    isOnline: false,
    roleColor: _green,
  ),
];

// Suggested helpers (no chat history yet)
final List<_ChatContact> _suggested = [
  _ChatContact(
    name: 'Dr. Sameer Joshi',
    role: 'Psychiatrist',
    specialty: 'Child & Adolescent',
    avatar: 'SJ',
    lastMessage: 'Tap to start a conversation',
    lastTime: '',
    unread: 0,
    isOnline: true,
    roleColor: _blue,
  ),
  _ChatContact(
    name: 'Meena Iyer',
    role: 'Counsellor',
    specialty: 'Relationship Therapy',
    avatar: 'MI',
    lastMessage: 'Tap to start a conversation',
    lastTime: '',
    unread: 0,
    isOnline: false,
    roleColor: _orange,
  ),
  _ChatContact(
    name: 'Ankit Singh',
    role: 'Buddy',
    specialty: 'Peer Support',
    avatar: 'AN',
    lastMessage: 'Tap to start a conversation',
    lastTime: '',
    unread: 0,
    isOnline: true,
    roleColor: _green,
  ),
];

// ─── Screen ──────────────────────────────────────────────────────────────────

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  String _search = '';
  final _searchCtrl = TextEditingController();
  String _filter = 'All';

  final _filters = ['All', 'Psychiatrist', 'Counsellor', 'Buddy'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_ChatContact> get _filteredContacts {
    return _allContacts.where((c) {
      final matchSearch =
          _search.isEmpty ||
          c.name.toLowerCase().contains(_search.toLowerCase()) ||
          c.specialty.toLowerCase().contains(_search.toLowerCase());
      final matchFilter = _filter == 'All' || c.role == _filter;
      return matchSearch && matchFilter;
    }).toList();
  }

  List<_ChatContact> get _filteredSuggested {
    return _suggested.where((c) {
      final matchSearch =
          _search.isEmpty ||
          c.name.toLowerCase().contains(_search.toLowerCase()) ||
          c.specialty.toLowerCase().contains(_search.toLowerCase());
      final matchFilter = _filter == 'All' || c.role == _filter;
      return matchSearch && matchFilter;
    }).toList();
  }

  int get _totalUnread => _allContacts.fold(0, (sum, c) => sum + c.unread);

  @override
  Widget build(BuildContext context) {
    final statusH = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildHeader(statusH),
          _buildSearchBar(),
          _buildFilterChips(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [_buildChatsTab(), _buildSuggestedTab()],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(double statusH) {
    return Container(
      padding: EdgeInsets.only(top: statusH + 16, bottom: 20, left: 20, right: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Messages',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _totalUnread > 0
                      ? '$_totalUnread unread message${_totalUnread > 1 ? 's' : ''}'
                      : 'All caught up!',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          // Unread badge
          if (_totalUnread > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$_totalUnread new',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Search Bar ────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Container(
      color: const Color(0xFFFF8C42),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: TextField(
          controller: _searchCtrl,
          style: GoogleFonts.inter(color: Colors.black, fontSize: 14),
          onChanged: (v) => setState(() => _search = v),
          decoration: InputDecoration(
            hintText: 'Search...',
            hintStyle: GoogleFonts.inter(
              color: Colors.black,
              fontSize: 14,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: Colors.white.withValues(alpha: 0.6),
              size: 20,
            ),
            suffixIcon: _search.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.close_rounded,
                        color: Colors.white.withValues(alpha: 0.6)),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _search = '');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  // ─── Filter Chips ──────────────────────────────────────────────────────────

  Widget _buildFilterChips() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _filters.map((f) {
            final sel = _filter == f;
            Color chipColor;
            switch (f) {
              case 'Psychiatrist':
                chipColor = _blue;
                break;
              case 'Counsellor':
                chipColor = _orange;
                break;
              case 'Buddy':
                chipColor = _green;
                break;
              default:
                chipColor = _textDark;
            }
            return GestureDetector(
              onTap: () => setState(() => _filter = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: sel ? chipColor : Colors.transparent,
                  border: Border.all(
                    color: sel ? chipColor : Colors.grey.shade300,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  f,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sel ? Colors.white : _textMid,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ─── Tab Bar ───────────────────────────────────────────────────────────────

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tab,
        indicatorColor: _orange,
        indicatorWeight: 3,
        labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
        labelColor: _orange,
        unselectedLabelColor: _textMid,
        tabs: const [
          Tab(text: 'My Chats'),
          Tab(text: 'Suggested'),
        ],
      ),
    );
  }

  // ─── Chats Tab ─────────────────────────────────────────────────────────────

  Widget _buildChatsTab() {
    final contacts = _filteredContacts;
    if (contacts.isEmpty) {
      return _buildEmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No chats found',
        subtitle: 'Try changing your search or filter',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: contacts.length,
      itemBuilder: (_, i) => _buildContactTile(contacts[i]),
    );
  }

  // ─── Suggested Tab ─────────────────────────────────────────────────────────

  Widget _buildSuggestedTab() {
    final contacts = _filteredSuggested;
    if (contacts.isEmpty) {
      return _buildEmptyState(
        icon: Icons.people_outline_rounded,
        title: 'No suggestions found',
        subtitle: 'Try adjusting your filters',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(
            'Start a new conversation',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: _textMid,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: contacts.length,
            itemBuilder: (_, i) => _buildContactTile(
              contacts[i],
              isSuggested: true,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Contact Tile ──────────────────────────────────────────────────────────

  Widget _buildContactTile(_ChatContact c, {bool isSuggested = false}) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatWithPsychiatristScreen(
            psychiatristName: c.name,
            specialty: c.specialty,
            psychiatristImage: c.avatar,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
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
            // Avatar with online indicator
            Stack(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: c.roleColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      c.avatar,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: c.roleColor,
                      ),
                    ),
                  ),
                ),
                if (c.isOnline)
                  Positioned(
                    bottom: 1,
                    right: 1,
                    child: Container(
                      width: 13,
                      height: 13,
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
            // Name, role, last message
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.name,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: _textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (c.lastTime.isNotEmpty)
                        Text(
                          c.lastTime,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: c.unread > 0 ? _orange : _textMid,
                            fontWeight: c.unread > 0
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // Role badge + specialty
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.roleColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          c.role,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: c.roleColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          c.specialty,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: _textMid,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  // Last message
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isSuggested ? '👋 Start a conversation' : c.lastMessage,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: isSuggested
                                ? _orange
                                : (c.unread > 0 ? _textDark : _textMid),
                            fontWeight: c.unread > 0
                                ? FontWeight.w600
                                : FontWeight.normal,
                            fontStyle: isSuggested
                                ? FontStyle.italic
                                : FontStyle.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (c.unread > 0)
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: _orange,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${c.unread}',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      if (isSuggested)
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 13,
                          color: _orange,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ───────────────────────────────────────────────────────────

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _orange.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: _orange, size: 32),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: GoogleFonts.inter(fontSize: 13, color: _textMid),
          ),
        ],
      ),
    );
  }
}
