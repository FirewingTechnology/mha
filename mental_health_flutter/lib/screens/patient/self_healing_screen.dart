import 'package:flutter/material.dart';
import '../../config/theme_config.dart';
import '../../widgets/custom_card.dart';

class SelfHealingScreen extends StatefulWidget {
  const SelfHealingScreen({super.key});

  @override
  State<SelfHealingScreen> createState() => _SelfHealingScreenState();
}

class _SelfHealingScreenState extends State<SelfHealingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Self Healing'),
        backgroundColor: ThemeConfig.primaryColor,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Meditation'),
            Tab(text: 'Motion'),
            Tab(text: 'Activities'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          MeditationTab(),
          MotionTab(),
          ActivitiesTab(),
        ],
      ),
    );
  }
}

class MeditationTab extends StatelessWidget {
  const MeditationTab({super.key});

  @override
  Widget build(BuildContext context) {
    final sessions = [
      MeditationSession(
        title: 'Stress Relief',
        duration: '10 min',
        instructor: 'Calm Mind',
        level: 'Beginner',
        description: 'A calming meditation to release stress and anxiety.',
      ),
      MeditationSession(
        title: 'Sleep Better',
        duration: '20 min',
        instructor: 'Deep Sleep',
        level: 'Beginner',
        description: 'Prepare your mind and body for better sleep.',
      ),
      MeditationSession(
        title: 'Focus Boost',
        duration: '15 min',
        instructor: 'Clear Mind',
        level: 'Intermediate',
        description: 'Improve concentration and mental clarity.',
      ),
      MeditationSession(
        title: 'Body Scan',
        duration: '25 min',
        instructor: 'Body Awareness',
        level: 'Intermediate',
        description: 'Connect with your body through mindful scanning.',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Guided Meditations',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...sessions.map((session) => _buildSessionCard(session)),
        ],
      ),
    );
  }

  Widget _buildSessionCard(MeditationSession session) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    session.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getLevelColor(session.level),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    session.level,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              session.description,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      session.duration,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.person, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      session.instructor,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ThemeConfig.secondaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'Beginner':
        return Colors.green;
      case 'Intermediate':
        return Colors.orange;
      case 'Advanced':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class MotionTab extends StatelessWidget {
  const MotionTab({super.key});

  @override
  Widget build(BuildContext context) {
    final exercises = [
      Motion(
        title: 'Yoga for Anxiety',
        duration: '20 min',
        intensity: 'Low',
        description: 'Gentle yoga poses to calm anxiety.',
        caloriesBurn: '80',
      ),
      Motion(
        title: 'Walking Meditation',
        duration: '15 min',
        intensity: 'Low',
        description: 'Peaceful walk with mindfulness.',
        caloriesBurn: '50',
      ),
      Motion(
        title: 'Dance Therapy',
        duration: '30 min',
        intensity: 'Medium',
        description: 'Express yourself through movement.',
        caloriesBurn: '150',
      ),
      Motion(
        title: 'Stretching Routine',
        duration: '10 min',
        intensity: 'Low',
        description: 'Release muscle tension.',
        caloriesBurn: '30',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Movement & Exercise',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...exercises.map((motion) => _buildMotionCard(motion)),
        ],
      ),
    );
  }

  Widget _buildMotionCard(Motion motion) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    motion.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getIntensityColor(motion.intensity),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    motion.intensity,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              motion.description,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      motion.duration,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const Icon(Icons.local_fire_department,
                        size: 14, color: Colors.red),
                    const SizedBox(width: 4),
                    Text(
                      '${motion.caloriesBurn} cal',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ThemeConfig.secondaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getIntensityColor(String intensity) {
    switch (intensity) {
      case 'Low':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'High':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class ActivitiesTab extends StatelessWidget {
  const ActivitiesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final activities = [
      Activity(
        title: 'Journaling',
        description: 'Express your thoughts and feelings.',
        icon: Icons.edit,
      ),
      Activity(
        title: 'Gratitude Practice',
        description: 'List things you are grateful for.',
        icon: Icons.favorite,
      ),
      Activity(
        title: 'Breathing Exercises',
        description: 'Calm your mind with proper breathing.',
        icon: Icons.air,
      ),
      Activity(
        title: 'Art Therapy',
        description: 'Create art to express yourself.',
        icon: Icons.palette,
      ),
      Activity(
        title: 'Music Therapy',
        description: 'Listen to healing music.',
        icon: Icons.music_note,
      ),
      Activity(
        title: 'Nature Walk',
        description: 'Connect with nature for wellness.',
        icon: Icons.nature,
      ),
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: activities.length,
      itemBuilder: (context, index) {
        final activity = activities[index];
        return _buildActivityCard(activity);
      },
    );
  }

  Widget _buildActivityCard(Activity activity) {
    return Card(
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ThemeConfig.secondaryColor.withOpacity(0.2),
                ),
                child: Icon(
                  activity.icon,
                  color: ThemeConfig.secondaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                activity.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                activity.description,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: ThemeConfig.secondaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                ),
                child: const Text(
                  'Start',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MeditationSession {
  final String title;
  final String duration;
  final String instructor;
  final String level;
  final String description;

  MeditationSession({
    required this.title,
    required this.duration,
    required this.instructor,
    required this.level,
    required this.description,
  });
}

class Motion {
  final String title;
  final String duration;
  final String intensity;
  final String description;
  final String caloriesBurn;

  Motion({
    required this.title,
    required this.duration,
    required this.intensity,
    required this.description,
    required this.caloriesBurn,
  });
}

class Activity {
  final String title;
  final String description;
  final IconData icon;

  Activity({
    required this.title,
    required this.description,
    required this.icon,
  });
}
