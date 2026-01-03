import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:game_app/services/storage_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  Map<String, int> _highScores = {};

  @override
  void initState() {
    super.initState();
    _loadHighScores();
  }

  // 🔹 Jab bhi screen visible ho, high scores reload karo
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadHighScores();
  }

  Future<void> _loadHighScores() async {
    try {
      final nm = await _storage.getHighScore(StorageService.keyNumberMerge);
      final wg = await _storage.getHighScore(StorageService.keyWordGuess);
      final pm = await _storage.getHighScore(StorageService.keyPictureMatch);

      if (mounted) {
        setState(() {
          _highScores = {
            StorageService.keyNumberMerge: nm,
            StorageService.keyWordGuess: wg,
            StorageService.keyPictureMatch: pm,
          };
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Brain Games'),
        centerTitle: true,
      ),

      // 🔹 DRAWER
      drawer: _buildDrawer(context),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Choose a Game',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn().slideY(begin: -0.2, end: 0),

            const SizedBox(height: 24),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.9,
                children: [
                  _buildGameCard(
                    context,
                    title: 'Number Merge',
                    subtitle: '2048 Style Puzzle',
                    icon: Icons.grid_4x4,
                    color: Colors.purpleAccent,
                    route: '/number_merge',
                    highScore: _highScores[StorageService.keyNumberMerge] ?? 0,
                  ),

                  _buildGameCard(
                    context,
                    title: 'Word Guess',
                    subtitle: 'Guess the word',
                    icon: Icons.abc,
                    color: Colors.greenAccent,
                    route: '/word_guess',
                    highScore: _highScores[StorageService.keyWordGuess] ?? 0,
                  ),

                  _buildGameCard(
                    context,
                    title: 'Picture Match',
                    subtitle: 'Test your memory',
                    icon: Icons.image,
                    color: Colors.orangeAccent,
                    route: '/picture_match',
                    highScore: _highScores[StorageService.keyPictureMatch] ?? 0,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= DRAWER =================

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple, Colors.black],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: const [
                        Icon(Icons.videogame_asset, size: 48, color: Colors.white),
                        SizedBox(width: 12),
                        Text(
                          'MindMix',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/settings');
            },
          ),

          ListTile(
            leading: const Icon(Icons.emoji_events),
            title: const Text('High Scores'),
            onTap: () async {
              Navigator.pop(context);
              // 🔹 High Scores screen se wapas aane par reload
              await Navigator.pushNamed(context, '/high_scores');
              _loadHighScores();
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              Navigator.pop(context);
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
    );
  }

  // ================= GAME CARD =================

  Widget _buildGameCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
    required int highScore,
  }) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          // 🔹 Game se wapas aane par high scores reload
          await Navigator.pushNamed(context, route);
          _loadHighScores();
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.25),
                Colors.transparent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color.withOpacity(0.25),
                child: Icon(icon, size: 34, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'High Score',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                highScore.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= LOGOUT DIALOG =================

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}