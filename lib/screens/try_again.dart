import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:game_app/services/storage_service.dart';

class TryAgainScreen extends StatefulWidget {
  final int score;
  final String gameKey; // Game ki key pass karni hogi

  const TryAgainScreen({
    super.key, 
    required this.score,
    required this.gameKey,
  });

  @override
  State<TryAgainScreen> createState() => _TryAgainScreenState();
}

class _TryAgainScreenState extends State<TryAgainScreen> {
  final StorageService _storage = StorageService();

  @override
  void initState() {
    super.initState();
    _saveScore();
  }

  Future<void> _saveScore() async {
    await _storage.saveHighScore(widget.gameKey, widget.score);
    print('✅ Score Saved (${widget.gameKey}): ${widget.score}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.black, Colors.deepPurple],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.sentiment_dissatisfied,
              size: 100,
              color: Colors.white,
            ).animate().scale(),

            const SizedBox(height: 20),

            const Text(
              'Game Over',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ).animate().fadeIn(),

            const SizedBox(height: 10),

            Text(
              'Your Score: ${widget.score}',
              style: const TextStyle(fontSize: 20),
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 40),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context, true); // true = restart
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
            ),

            const SizedBox(height: 16),

            TextButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text(
                'Back to Home',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}