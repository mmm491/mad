import 'package:flutter/material.dart';
import 'dart:math';
import 'package:game_app/screens/pause_dialog.dart';
import 'package:game_app/screens/win_screen.dart';
import 'package:game_app/services/storage_service.dart';

class WordGuessScreen extends StatefulWidget {
  const WordGuessScreen({super.key});

  @override
  State<WordGuessScreen> createState() => _WordGuessScreenState();
}

class _WordGuessScreenState extends State<WordGuessScreen> {
  final List<String> wordList = [
    "FLUTTER",
    "WIDGET",
    "STATE",
    "COLUMN",
    "DART",
  ];

  final int gridSize = 8;
  late List<List<String>> gridLetters;
  late List<List<bool>> permanentSelection;
  List<Point<int>> currentSelection = [];
  Set<String> foundWords = {};
  int score = 0;
  Point<int>? lastPoint;
  Point<int>? direction;
  final StorageService _storage = StorageService();

  @override
  void initState() {
    super.initState();
    _generateGrid();
  }

  void _generateGrid() {
    gridLetters = List.generate(
        gridSize, (_) => List.generate(gridSize, (_) => ''));
    permanentSelection = List.generate(
        gridSize, (_) => List.generate(gridSize, (_) => false));

    final random = Random();

    // Place each word in random direction
    for (var word in wordList) {
      bool placed = false;
      int attempts = 0;

      while (!placed && attempts < 100) {
        attempts++;
        
        // Random direction: 0=horizontal, 1=vertical, 2=diagonal
        int dirType = random.nextInt(3);
        int dr = 0, dc = 0;
        
        if (dirType == 0) {
          dr = 0;
          dc = 1; // horizontal
        } else if (dirType == 1) {
          dr = 1;
          dc = 0; // vertical
        } else {
          dr = 1;
          dc = 1; // diagonal
        }

        // Random start position
        int maxR = dirType == 0 ? gridSize : gridSize - word.length;
        int maxC = dirType == 1 ? gridSize : gridSize - word.length;
        
        int r = random.nextInt(max(1, maxR));
        int c = random.nextInt(max(1, maxC));

        // Check if word fits
        bool canPlace = true;
        for (int i = 0; i < word.length; i++) {
          int newR = r + dr * i;
          int newC = c + dc * i;
          if (newR >= gridSize || newC >= gridSize ||
              (gridLetters[newR][newC] != '' && 
               gridLetters[newR][newC] != word[i])) {
            canPlace = false;
            break;
          }
        }

        if (canPlace) {
          for (int i = 0; i < word.length; i++) {
            gridLetters[r + dr * i][c + dc * i] = word[i];
          }
          placed = true;
        }
      }
    }

    // Fill empty cells with random letters
    for (int x = 0; x < gridSize; x++) {
      for (int y = 0; y < gridSize; y++) {
        if (gridLetters[x][y] == '') {
          gridLetters[x][y] = _randomLetter();
        }
      }
    }

    setState(() {});
  }

  String _randomLetter() {
    const letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    return letters[Random().nextInt(letters.length)];
  }

  void _onCellTap(int r, int c) async {
    final p = Point(r, c);
    if (permanentSelection[r][c]) return;

    if (currentSelection.isEmpty) {
      currentSelection.add(p);
      lastPoint = p;
      direction = null;
    } else {
      int dr = p.x - lastPoint!.x;
      int dc = p.y - lastPoint!.y;

      if (dr.abs() > 1 || dc.abs() > 1) {
        _clearTemp();
        return;
      }

      if (direction == null) {
        direction = Point(dr, dc);
      } else if (direction!.x != dr || direction!.y != dc) {
        _clearTemp();
        return;
      }

      currentSelection.add(p);
      lastPoint = p;
    }

    setState(() {});

    // Auto-check
    String selectedWord =
        currentSelection.map((p) => gridLetters[p.x][p.y]).join();
    if (wordList.contains(selectedWord) &&
        !foundWords.contains(selectedWord)) {
      foundWords.add(selectedWord);
      score += selectedWord.length * 10;
      for (var p in currentSelection) {
        permanentSelection[p.x][p.y] = true;
      }
      _clearTemp();

      // Check for win
      if (foundWords.length == wordList.length) {
        bool? restart = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WinScreen(
              score: score,
              gameKey: StorageService.keyWordGuess,
            ),
          ),
        );
        if (restart == true) {
          _restartGame();
        } else {
          Navigator.pop(context);
        }
      }
    }
  }

  void _clearTemp() {
    currentSelection.clear();
    lastPoint = null;
    direction = null;
    setState(() {});
  }

  void _restartGame() {
    score = 0;
    foundWords.clear();
    currentSelection.clear();
    _generateGrid();
  }

  void _pauseGame() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PauseDialog(
        onResume: () => Navigator.pop(context),
        onMainMenu: () {
          Navigator.pop(context); // close dialog
          Navigator.pop(context); // exit game to home
        },
        currentScore: score,
        gameKey: StorageService.keyWordGuess,
      ),
    );
  }

  bool _isSelected(int r, int c) {
    return permanentSelection[r][c] ||
        currentSelection.contains(Point(r, c));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Word Guess"),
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
          const SizedBox(height: 6),
          Text("Score: $score",
              style: const TextStyle(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: wordList.map((w) {
              bool found = foundWords.contains(w);
              return Chip(
                backgroundColor: found ? Colors.green : Colors.grey[800],
                label: Text(w,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                double cellSize = min(
                  constraints.maxWidth / gridSize,
                  constraints.maxHeight / gridSize,
                ) - 4;

                return Center(
                  child: SizedBox(
                    width: cellSize * gridSize + (gridSize - 1) * 4,
                    height: cellSize * gridSize + (gridSize - 1) * 4,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: gridSize * gridSize,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridSize,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                      ),
                      itemBuilder: (_, i) {
                        int r = i ~/ gridSize;
                        int c = i % gridSize;
                        return GestureDetector(
                          onTap: () => _onCellTap(r, c),
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _isSelected(r, c)
                                  ? Colors.teal
                                  : Colors.grey[800],
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Text(
                                  gridLetters[r][c],
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: cellSize * 0.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}