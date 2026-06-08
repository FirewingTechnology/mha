import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  final List<Game> games = [
    Game(
      title: 'Mindfulness Memory',
      description: 'Improve focus and memory with mindful games',
      icon: Icons.grid_on,
      category: 'Cognitive',
      difficulty: 'Easy',
      duration: '5-10 min',
      highScore: 850,
    ),
    Game(
      title: 'Anxiety Buster',
      description: 'Interactive game to manage stress and anxiety',
      icon: Icons.sports_esports,
      category: 'Relaxation',
      difficulty: 'Easy',
      duration: '3-5 min',
      highScore: null,
    ),
    Game(
      title: 'Emotion Balance',
      description: 'Learn to recognize and balance emotions',
      icon: Icons.emoji_emotions,
      category: 'Emotional',
      difficulty: 'Medium',
      duration: '8-12 min',
      highScore: 1200,
    ),
    Game(
      title: 'Color Therapy',
      description: 'Relax with color-matching and harmony games',
      icon: Icons.palette,
      category: 'Creative',
      difficulty: 'Easy',
      duration: '5-8 min',
      highScore: 750,
    ),
    Game(
      title: 'Breathing Challenge',
      description: 'Master breathing techniques through interactive play',
      icon: Icons.air,
      category: 'Breathing',
      difficulty: 'Medium',
      duration: '3-4 min',
      highScore: 420,
    ),
    Game(
      title: 'Sleep Stories',
      description: 'Immersive stories to help you sleep better',
      icon: Icons.book,
      category: 'Sleep',
      difficulty: 'Easy',
      duration: '15-30 min',
      highScore: null,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relaxing Games'),
        backgroundColor: ThemeConfig.primaryColor,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85,
        ),
        itemCount: games.length,
        itemBuilder: (context, index) {
          return _buildGameCard(games[index]);
        },
      ),
    );
  }

  Widget _buildGameCard(Game game) {
    return Card(
      child: InkWell(
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  color: ThemeConfig.secondaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  game.icon,
                  color: ThemeConfig.secondaryColor,
                  size: 32,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                game.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                game.description,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getDifficultyColor(game.difficulty),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          game.difficulty,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        game.duration,
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  if (game.highScore != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'High Score: ${game.highScore}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: ThemeConfig.secondaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ThemeConfig.secondaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                      ),
                      child: const Text(
                        'Play',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'Hard':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class Game {
  final String title;
  final String description;
  final IconData icon;
  final String category;
  final String difficulty;
  final String duration;
  final int? highScore;

  Game({
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
    required this.difficulty,
    required this.duration,
    this.highScore,
  });
}
