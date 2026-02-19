import 'package:flutter/material.dart';
import '../../game/penguin_game.dart';

/// Game over screen showing final score, high score, and retry/menu buttons.
class GameOverOverlay extends StatelessWidget {
  final PenguinGame game;

  const GameOverOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final score = game.scoreManager.score;
    final highScore = game.scoreManager.highScore;
    final isNewRecord = game.scoreManager.isNewHighScore;
    final distance = game.scoreManager.distanceMeters;

    return Container(
      color: const Color(0xCC0A1628),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF0A3D62),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x55A7D7F5), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'GAME OVER',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFF0F8FF),
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 24),

              // Score
              Text(
                '$score',
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2DD881),
                ),
              ),
              Text(
                '${distance}m travelled',
                style: const TextStyle(fontSize: 16, color: Color(0xAAA7D7F5)),
              ),
              const SizedBox(height: 12),

              // High score / new record
              if (isNewRecord)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x33FFD700),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFD700)),
                  ),
                  child: const Text(
                    '🏆 NEW HIGH SCORE!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD700),
                    ),
                  ),
                )
              else
                Text(
                  '🏆 Best: $highScore',
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xAAF0F8FF),
                  ),
                ),

              const SizedBox(height: 32),

              // Retry button
              _GameOverButton(
                label: '🔄  RETRY',
                color: const Color(0xFF2DD881),
                onTap: () => game.startGame(),
              ),
              const SizedBox(height: 12),

              // Main menu button
              _GameOverButton(
                label: '🏠  MENU',
                color: const Color(0xFFA7D7F5),
                onTap: () => game.goToMainMenu(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameOverButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _GameOverButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
