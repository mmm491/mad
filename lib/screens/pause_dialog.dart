import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:game_app/screens/try_again.dart';

class PauseDialog extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onMainMenu;
  final int currentScore; // Current game score
  final String gameKey; // Game key for storage

  const PauseDialog({
    super.key,
    required this.onResume,
    required this.onMainMenu,
    required this.currentScore,
    required this.gameKey,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF121212).withOpacity(0.95),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFBB86FC),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFBB86FC),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.pause_circle_filled,
              size: 80,
              color: Color(0xFFBB86FC),
            ).animate().scale(),

            const SizedBox(height: 16),

            const Text(
              'Game Paused',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ).animate().fadeIn(),

            const SizedBox(height: 28),

            // ▶ Resume
            _buildButton(
              icon: Icons.play_arrow,
              label: 'Resume',
              background: const Color(0xFFBB86FC).withOpacity(0.85),
              textColor: Colors.white,
              onTap: onResume,
            ),

            const SizedBox(height: 14),

            // ⛔ End Game
            _buildButton(
              icon: Icons.stop_circle,
              label: 'End Game',
              background: const Color(0xFFCF6679),
              textColor: Colors.white,
              onTap: () {
                Navigator.pop(context); // close pause dialog
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TryAgainScreen(
                      score: currentScore,
                      gameKey: gameKey,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 14),

            // 🏠 Main Menu
            _buildButton(
              icon: Icons.home,
              label: 'Main Menu',
              background: const Color(0xFFBB86FC),
              textColor: Colors.white,
              onTap: () {
                Navigator.pop(context); // close dialog
                onMainMenu();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required Color background,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 6,
        ),
      ).animate().slideY(begin: 0.3, end: 0).fadeIn(),
    );
  }
}