import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:game_app/services/storage_service.dart';
import 'package:game_app/screens/pause_dialog.dart';
import 'package:game_app/screens/try_again.dart';
import 'dart:math';

// ==================== TILE MODEL ====================
class Tile {
  int value;
  String key;

  Tile(this.value)
      : key = DateTime.now().microsecondsSinceEpoch.toString() +
            Random().nextInt(10000).toString();
}

// ==================== GAME LOGIC ====================
class NumberMergeLogic {
  late List<List<Tile?>> grid;
  int score = 0;

  NumberMergeLogic() {
    reset();
  }

  void reset() {
    grid = List.generate(4, (_) => List.generate(4, (_) => null));
    score = 0;
    addNewTile();
    addNewTile();
  }

  void addNewTile() {
    List<Point<int>> empty = [];
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (grid[i][j] == null) empty.add(Point(i, j));
      }
    }
    if (empty.isEmpty) return;

    final pos = empty[Random().nextInt(empty.length)];
    grid[pos.x][pos.y] = Tile(Random().nextInt(10) < 9 ? 2 : 4);
  }

  // ---- helper to merge a line to the left (2048 rules) ----
  List<Tile?> _mergeLineLeft(List<Tile?> line) {
    // remove nulls
    List<Tile> filtered = line.where((t) => t != null).cast<Tile>().toList();

    List<Tile?> merged = [];
    int i = 0;

    while (i < filtered.length) {
      if (i + 1 < filtered.length &&
          filtered[i].value == filtered[i + 1].value) {
        int newVal = filtered[i].value * 2;
        merged.add(Tile(newVal));
        score += newVal;
        i += 2;
      } else {
        merged.add(filtered[i]);
        i += 1;
      }
    }

    while (merged.length < 4) {
      merged.add(null);
    }
    return merged;
  }

  bool moveLeft() {
    bool moved = false;

    for (int i = 0; i < 4; i++) {
      List<Tile?> oldRow = List<Tile?>.from(grid[i]);
      List<Tile?> newRow = _mergeLineLeft(oldRow);

      for (int j = 0; j < 4; j++) {
        if (oldRow[j]?.value != newRow[j]?.value) {
          moved = true;
        }
      }
      grid[i] = newRow;
    }

    return moved;
  }

  bool moveRight() {
    bool moved = false;

    for (int i = 0; i < 4; i++) {
      List<Tile?> oldRow = List<Tile?>.from(grid[i]);
      List<Tile?> reversed = List<Tile?>.from(oldRow.reversed);
      List<Tile?> mergedReversed = _mergeLineLeft(reversed);
      List<Tile?> newRow = List<Tile?>.from(mergedReversed.reversed);

      for (int j = 0; j < 4; j++) {
        if (oldRow[j]?.value != newRow[j]?.value) {
          moved = true;
        }
      }
      grid[i] = newRow;
    }

    return moved;
  }

  bool moveUp() {
    bool moved = false;

    for (int j = 0; j < 4; j++) {
      // extract column
      List<Tile?> col = [];
      for (int i = 0; i < 4; i++) {
        col.add(grid[i][j]);
      }

      List<Tile?> oldCol = List<Tile?>.from(col);
      List<Tile?> newCol = _mergeLineLeft(col);

      for (int i = 0; i < 4; i++) {
        if (oldCol[i]?.value != newCol[i]?.value) {
          moved = true;
        }
        grid[i][j] = newCol[i];
      }
    }

    return moved;
  }

  bool moveDown() {
    bool moved = false;

    for (int j = 0; j < 4; j++) {
      // extract column bottom-to-top
      List<Tile?> col = [];
      for (int i = 3; i >= 0; i--) {
        col.add(grid[i][j]);
      }

      List<Tile?> oldCol = List<Tile?>.from(col);
      List<Tile?> mergedReversed = _mergeLineLeft(col);
      List<Tile?> newCol = List<Tile?>.from(mergedReversed.reversed);

      for (int i = 0; i < 4; i++) {
        if (grid[i][j]?.value != newCol[i]?.value) {
          moved = true;
        }
        grid[i][j] = newCol[i];
      }
    }

    return moved;
  }

  bool canMove() {
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (grid[i][j] == null) return true;
        if (j < 3 &&
            grid[i][j] != null &&
            grid[i][j + 1] != null &&
            grid[i][j]!.value == grid[i][j + 1]!.value) return true;
        if (i < 3 &&
            grid[i][j] != null &&
            grid[i + 1][j] != null &&
            grid[i][j]!.value == grid[i + 1][j]!.value) return true;
      }
    }
    return false;
  }

  bool hasWon() {
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        if (grid[i][j]?.value == 2048) return true;
      }
    }
    return false;
  }
}

// ==================== UI SCREEN ====================
enum GameState { playing, paused, won, lost }

class NumberMergeScreen extends StatefulWidget {
  const NumberMergeScreen({super.key});

  @override
  State<NumberMergeScreen> createState() => _NumberMergeScreenState();
}

class _NumberMergeScreenState extends State<NumberMergeScreen> {
  final NumberMergeLogic _game = NumberMergeLogic();
  final StorageService _storage = StorageService();

  int _highScore = 0;
  GameState _gameState = GameState.playing;
  bool _hasShownWinDialog = false;

  @override
  void initState() {
    super.initState();
    _game.reset();
    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    final score = await _storage.getHighScore(StorageService.keyNumberMerge);
    setState(() => _highScore = score);
  }

  Future<void> _updateHighScore() async {
    if (_game.score > _highScore) {
      _highScore = _game.score;
      await _storage.saveHighScore(
        StorageService.keyNumberMerge,
        _highScore,
      );
      setState(() {});
    }
  }

  void _handleMove(bool Function() moveFn) {
    if (_gameState != GameState.playing) return;

    bool moved = moveFn();
    if (moved) {
      setState(() {});

      Future.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;

        _game.addNewTile();
        _updateHighScore();
        setState(() {});

        // Check win
        if (_game.hasWon() && !_hasShownWinDialog) {
          _hasShownWinDialog = true;
          _gameState = GameState.won;
          Future.delayed(const Duration(milliseconds: 300), _showWinDialog);
        }

        // Check game over
        if (!_game.canMove()) {
          _gameState = GameState.lost;
          Future.delayed(const Duration(milliseconds: 300), _showGameOverScreen);
        }
      });
    }
  }

  void _showWinDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('🎉 You Won!'),
        content: Text('You reached 2048!\nScore: ${_game.score}'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _gameState = GameState.playing);
            },
            child: const Text('Continue Playing'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _restartGame();
            },
            child: const Text('New Game'),
          ),
        ],
      ),
    );
  }

  void _showGameOverScreen() async {
    if (!mounted) return;
    bool? restart = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TryAgainScreen(
          score: _game.score,
          gameKey: StorageService.keyNumberMerge,
        ),
      ),
    );

    if (restart == true) {
      _restartGame();
    } else {
      if (mounted) Navigator.pop(context);
    }
  }

  void _pauseGame() {
    _gameState = GameState.paused;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PauseDialog(
        onResume: _resumeGame,
        onMainMenu: _goToMainMenu,
        currentScore: _game.score,
        gameKey: StorageService.keyNumberMerge,
      ),
    );
  }

  void _resumeGame() {
    Navigator.pop(context);
    setState(() => _gameState = GameState.playing);
  }

  void _restartGame() {
    setState(() {
      _game.reset();
      _gameState = GameState.playing;
      _hasShownWinDialog = false;
    });
  }

  void _goToMainMenu() {
    Navigator.pop(context);
    Navigator.pop(context);
  }

  Color _getTileColor(int value) {
    switch (value) {
      case 2:
        return Colors.cyan.withOpacity(0.6);
      case 4:
        return Colors.cyan;
      case 8:
        return Colors.blue;
      case 16:
        return Colors.indigo;
      case 32:
        return Colors.purple;
      case 64:
        return Colors.pink;
      case 128:
        return Colors.red;
      case 256:
        return Colors.orange;
      case 512:
        return Colors.amber;
      case 1024:
        return Colors.yellow;
      case 2048:
        return Colors.green;
      default:
        return Colors.grey.withOpacity(0.2);
    }
  }

  Color _getTextColor(int value) {
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text('Number Merge'),
        actions: [
          IconButton(
            icon: const Icon(Icons.pause),
            onPressed: _pauseGame,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _restartGame,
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
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: GestureDetector(
                  /// ✅ FIXED SWIPE LOGIC - Now works perfectly:
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity;
                    if (velocity == null || velocity.abs() < 300) return;
                    
                    // Swipe LEFT (negative X velocity)
                    if (velocity < 0) {
                      _handleMove(_game.moveLeft);
                    }
                    // Swipe RIGHT (positive X velocity)
                    else {
                      _handleMove(_game.moveRight);
                    }
                  },
                  onVerticalDragEnd: (details) {
                    final velocity = details.primaryVelocity;
                    if (velocity == null || velocity.abs() < 300) return;
                    
                    // Swipe UP (negative Y velocity)
                    if (velocity < 0) {
                      _handleMove(_game.moveUp);
                    }
                    // Swipe DOWN (positive Y velocity)
                    else {
                      _handleMove(_game.moveDown);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 16,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemBuilder: (_, index) {
                        final x = index ~/ 4;
                        final y = index % 4;
                        final tile = _game.grid[x][y];

                        return AnimatedContainer(
                          key: tile != null
                              ? ValueKey(tile.key)
                              : ValueKey('empty_${x}_$y'),
                          duration: const Duration(milliseconds: 150),
                          curve: Curves.easeInOut,
                          decoration: BoxDecoration(
                            color: tile == null
                                ? Colors.white10
                                : _getTileColor(tile.value),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: tile == null
                              ? null
                              : Text(
                                  '${tile.value}',
                                  style: TextStyle(
                                    fontSize: tile.value >= 1000 ? 24 : 32,
                                    fontWeight: FontWeight.bold,
                                    color: _getTextColor(tile.value),
                                  ),
                                ).animate(key: ValueKey(tile.key)).scale(
                                  duration: 150.ms,
                                  curve: Curves.easeOut,
                                ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Swipe to move tiles',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard(String label, int score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          Text(
            '$score',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
