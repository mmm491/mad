import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:game_app/models/picture_match_logic.dart';
import 'package:game_app/services/storage_service.dart';
import 'package:game_app/screens/pause_dialog.dart';
import 'package:game_app/screens/win_screen.dart';

enum GameState { playing, paused }

class PictureMatchScreen extends StatefulWidget {
  const PictureMatchScreen({super.key});

  @override
  State<PictureMatchScreen> createState() => _PictureMatchScreenState();
}

class _PictureMatchScreenState extends State<PictureMatchScreen> {
  final PictureMatchLogic _game = PictureMatchLogic();
  final StorageService _storage = StorageService();

  int _highScore = 0;
  GameState _gameState = GameState.playing;

  @override
  void initState() {
    super.initState();
    _game.reset();
    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    final score =
        await _storage.getHighScore(StorageService.keyPictureMatch);
    setState(() => _highScore = score);
  }

  // ---------------- PAUSE ----------------

  void _pauseGame() {
    _gameState = GameState.paused;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PauseDialog(
        currentScore: _game.score,
        gameKey: StorageService.keyPictureMatch,
        onResume: _resumeGame,
        onMainMenu: _goToMainMenu,
      ),
    );
  }

  void _resumeGame() {
    Navigator.pop(context);
    setState(() => _gameState = GameState.playing);
  }

  void _goToMainMenu() {
    Navigator.pop(context); // close dialog
    Navigator.pop(context); // exit game
  }

  // ---------------- GAME LOGIC ----------------

  void _onCardTap(int index) {
    if (_gameState != GameState.playing) return;

    setState(() {
      bool? result = _game.flipCard(index);

      if (result == false) {
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (!mounted || _gameState != GameState.playing) return;

          setState(() {
            List<int> flipped = [];
            for (int i = 0; i < _game.cards.length; i++) {
              if (_game.cards[i].isFlipped &&
                  !_game.cards[i].isMatched) {
                flipped.add(i);
              }
            }
            if (flipped.length == 2) {
              _game.flipBack(flipped[0], flipped[1]);
            }
          });
        });
      } else if (result == true && _game.isGameOver()) {
        _showWinScreen();
      }
    });
  }

  void _showWinScreen() async {
    bool? restart = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WinScreen(
          score: _game.score,
          gameKey: StorageService.keyPictureMatch,
        ),
      ),
    );

    if (restart == true) {
      setState(() => _game.reset());
    } else {
      Navigator.pop(context); // exit to home
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Picture Match'),
        actions: [
          IconButton(
            icon: const Icon(Icons.pause),
            onPressed: _pauseGame,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (_gameState == GameState.playing) {
                setState(() => _game.reset());
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildScoreCard('Score', _game.score),
                _buildScoreCard('Best', _highScore),
                _buildScoreCard('Moves', _game.moves),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                itemCount: _game.cards.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (_, index) {
                  final card = _game.cards[index];

                  return GestureDetector(
                    onTap: () => _onCardTap(index),
                    child: AnimatedContainer(
                      duration: 300.ms,
                      decoration: BoxDecoration(
                        color: card.isFlipped || card.isMatched
                            ? Theme.of(context)
                                .colorScheme
                                .primary
                            : Theme.of(context)
                                .colorScheme
                                .surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: card.isFlipped || card.isMatched
                          ? Icon(
                              card.icon,
                              size: 32,
                              color: Colors.white,
                            ).animate().scale()
                          : const Icon(
                              Icons.question_mark,
                              color: Colors.grey,
                            ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard(String label, int score) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        Text(
          '$score',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}