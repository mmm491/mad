import 'package:flutter/material.dart';
import 'package:game_app/services/storage_service.dart';

class HighScoreScreen extends StatefulWidget {
  const HighScoreScreen({super.key});

  @override
  State<HighScoreScreen> createState() => _HighScoreScreenState();
}

class _HighScoreScreenState extends State<HighScoreScreen> {
  final StorageService _storage = StorageService();
  Map<String, int> _highScores = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHighScores();
  }

  Future<void> _loadHighScores() async {
    final nm = await _storage.getHighScore(StorageService.keyNumberMerge);
    final wg = await _storage.getHighScore(StorageService.keyWordGuess);
    final pm = await _storage.getHighScore(StorageService.keyPictureMatch);

    print('📊 High Scores Screen:');
    print('Number Merge: $nm');
    print('Word Guess: $wg');
    print('Picture Match: $pm');

    setState(() {
      _highScores = {
        StorageService.keyNumberMerge: nm,
        StorageService.keyWordGuess: wg,
        StorageService.keyPictureMatch: pm,
      };
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('High Scores'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadHighScores();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildScoreTile(
                    icon: Icons.grid_4x4,
                    title: 'Number Merge',
                    score: _highScores[StorageService.keyNumberMerge] ?? 0,
                    color: Colors.purpleAccent,
                  ),
                  const Divider(),
                  _buildScoreTile(
                    icon: Icons.abc,
                    title: 'Word Guess',
                    score: _highScores[StorageService.keyWordGuess] ?? 0,
                    color: Colors.greenAccent,
                  ),
                  const Divider(),
                  _buildScoreTile(
                    icon: Icons.image,
                    title: 'Picture Match',
                    score: _highScores[StorageService.keyPictureMatch] ?? 0,
                    color: Colors.orangeAccent,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _showResetDialog,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Reset All Scores'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.withOpacity(0.2),
                      foregroundColor: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildScoreTile({
    required IconData icon,
    required String title,
    required int score,
    required Color color,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.2),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          score.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Scores?'),
        content: const Text(
          'This will permanently delete all your high scores. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Directly reset using SharedPreferences
              final prefs = await _storage.getPrefs();
              await prefs.setInt(StorageService.keyNumberMerge, 0);
              await prefs.setInt(StorageService.keyWordGuess, 0);
              await prefs.setInt(StorageService.keyPictureMatch, 0);
              
              Navigator.pop(context);
              _loadHighScores();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All scores have been reset'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}