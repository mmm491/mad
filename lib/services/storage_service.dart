import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String keyNumberMerge = 'highscore_number_merge';
  static const String keyWordGuess = 'highscore_word_guess';
  static const String keyPictureMatch = 'highscore_picture_match';

  // 🔹 Helper method for direct access to SharedPreferences
  Future<SharedPreferences> getPrefs() async {
    return await SharedPreferences.getInstance();
  }

  Future<void> saveHighScore(String gameKey, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final currentHigh = prefs.getInt(gameKey) ?? 0;
    if (score > currentHigh) {
      await prefs.setInt(gameKey, score);
    }
  }

  Future<int> getHighScore(String gameKey) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(gameKey) ?? 0;
  }

  // 🔹 Reset specific score (for future use)
  Future<void> resetScore(String gameKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(gameKey, 0);
  }

  // 🔹 Reset all scores
  Future<void> resetAllScores() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyNumberMerge, 0);
    await prefs.setInt(keyWordGuess, 0);
    await prefs.setInt(keyPictureMatch, 0);
  }
}