import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_theme.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const _AnimatedBackground(),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Header(),
                      const SizedBox(height: 24),
                      const _SearchBar(),
                      const SizedBox(height: 32),
                      const _SupportGroupsCarousel(),
                      const SizedBox(height: 32),
                      const _UpcomingEvents(),
                      const SizedBox(height: 32),
                      const _RecentDiscussions(),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 100,
            right: 20,
            child: FloatingActionButton(
              onPressed: () {},
              backgroundColor: AppTheme.primaryColor,
              elevation: 8,
              child: const Icon(Icons.edit, color: Colors.white),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .scaleXY(begin: 1.0, end: 1.05, duration: 1500.ms, curve: Curves.easeInOut),
          ),
        ],
      ),
    );
  }
}

class _AnimatedBackground extends StatelessWidget {
  const _AnimatedBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFE3F2FD), 
                Color(0xFFFAF9F6), 
                Color(0xFFFAF9F6),
              ],
              stops: [0.0, 0.4, 1.0],
            ),
          ),
        ),
        Positioned(
          top: -100,
          left: -50,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF90CAF9).withOpacity(0.3),
              boxShadow: [
                BoxShadow(color: const Color(0xFF90CAF9).withOpacity(0.3), blurRadius: 150, spreadRadius: 50),
              ],
            ),
          ),
        ).animate(onPlay: (c) => c.repeat(reverse: true)).move(duration: 4.seconds, begin: const Offset(0, 0), end: const Offset(20, 20)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Community', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('You are not alone. Connect with others who understand.', style: GoogleFonts.inter(fontSize: 16, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
        ],
      ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.1, end: 0),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))
          ],
        ),
        child: TextField(
          decoration: InputDecoration(
            hintText: 'Search groups, posts, topics...',
            hintStyle: GoogleFonts.inter(color: Colors.grey.shade400),
            prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            fillColor: Colors.transparent,
            filled: true,
          ),
        ),
      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
    );
  }
}

class _SupportGroupsCarousel extends StatelessWidget {
  const _SupportGroupsCarousel();

  static const groups = [
    {'title': 'Anxiety Support', 'members': '12.4k', 'color': Color(0xFFFFB5A7), 'icon': Icons.favorite_border},
    {'title': 'Mindfulness', 'members': '8.2k', 'color': Color(0xFFB5E2FA), 'icon': Icons.self_improvement},
    {'title': 'Depression Help', 'members': '15.1k', 'color': Color(0xFFE2C2FF), 'icon': Icons.wb_sunny_outlined},
    {'title': 'Student Stress', 'members': '5.6k', 'color': Color(0xFFFFF3B0), 'icon': Icons.school_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Support Groups', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              Text('See All', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: groups.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final group = groups[index];
              return Container(
                width: 140,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (group['color'] as Color).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: (group['color'] as Color).withOpacity(0.5), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: (group['color'] as Color).withOpacity(0.5), blurRadius: 8, offset: const Offset(0, 4))],
                      ),
                      child: Icon(group['icon'] as IconData, color: AppTheme.textPrimary, size: 24),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(group['title'] as String, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                        const SizedBox(height: 4),
                        Text('${group['members']} members', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.2, end: 0);
            },
          ),
        ),
      ],
    );
  }
}

class _UpcomingEvents extends StatelessWidget {
  const _UpcomingEvents();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Live Webinars', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF0077B6).withOpacity(0.8), const Color(0xFF00B4D8).withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('14', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('AUG', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.8))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Managing Work Stress', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text('Dr. Sarah Jenkins', style: GoogleFonts.inter(fontSize: 13, color: Colors.white.withOpacity(0.8))),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.access_time, color: Colors.white, size: 14),
                              const SizedBox(width: 4),
                              Text('7:00 PM EST', style: GoogleFonts.inter(fontSize: 12, color: Colors.white)),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1)),
        ],
      ),
    );
  }
}

class _RecentDiscussions extends StatelessWidget {
  const _RecentDiscussions();

  static const discussions = [
    {
      'author': 'Anonymous_Panda',
      'time': '2h ago',
      'title': 'How do you deal with panic attacks at work?',
      'content': 'I had a really bad episode today and didn\'t know what to do. Any tips for managing them quickly?',
      'likes': 124,
      'comments': 45,
    },
    {
      'author': 'MindfulJourney',
      'time': '5h ago',
      'title': 'Just reached 30 days of daily meditation!',
      'content': 'It was hard at first, but I feel so much more grounded now. Keep at it everyone!',
      'likes': 342,
      'comments': 28,
    },
    {
      'author': 'Seeker99',
      'time': '1d ago',
      'title': 'Finding it hard to sleep lately',
      'content': 'My thoughts keep racing as soon as I hit the bed. Tried chamomile tea, but no luck yet.',
      'likes': 89,
      'comments': 62,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Discussions', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              const Icon(Icons.filter_list_rounded, color: AppTheme.primaryColor),
            ],
          ),
          const SizedBox(height: 16),
          ...discussions.map((d) {
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
                border: Border.all(color: Colors.grey.shade100, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(d['author'].toString()[0].toUpperCase(), style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d['author'] as String, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textPrimary)),
                            Text(d['time'] as String, style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                      const Icon(Icons.more_horiz, color: AppTheme.textSecondary),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(d['title'] as String, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  Text(d['content'] as String, style: GoogleFonts.inter(fontSize: 14, color: AppTheme.textSecondary, height: 1.4)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildInteraction(Icons.favorite_border, '${d['likes']}'),
                      const SizedBox(width: 24),
                      _buildInteraction(Icons.chat_bubble_outline, '${d['comments']}'),
                      const Spacer(),
                      const Icon(Icons.share_outlined, color: AppTheme.textSecondary, size: 20),
                    ],
                  )
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.1, end: 0);
          }),
        ],
      ),
    );
  }

  Widget _buildInteraction(IconData icon, String count) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.textSecondary, size: 20),
        const SizedBox(width: 6),
        Text(count, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
      ],
    );
  }
}

