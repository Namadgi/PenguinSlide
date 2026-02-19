import 'package:flutter/material.dart';
import '../../game/penguin_game.dart';

/// Main menu overlay with title, play button, and high score display.
class MainMenu extends StatelessWidget {
  final PenguinGame game;

  const MainMenu({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A1628), Color(0xFF0A3D62)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Title
            const Text('🐧', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 8),
            const Text(
              'PENGUIN SLIDE',
              style: TextStyle(
                fontFamily: 'Helvetica',
                fontSize: 42,
                fontWeight: FontWeight.w900,
                color: Color(0xFFF0F8FF),
                letterSpacing: 4,
                shadows: [Shadow(color: Color(0xFF2DD881), blurRadius: 20)],
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'An Antarctic Adventure',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xAAA7D7F5),
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 60),

            // Play button
            _MenuButton(
              label: '▶  PLAY',
              color: const Color(0xFF2DD881),
              onTap: () => game.startGame(),
            ),
            const SizedBox(height: 16),

            // High score
            if (game.scoreManager.highScore > 0)
              Text(
                '🏆 Best: ${game.scoreManager.highScore}',
                style: const TextStyle(fontSize: 18, color: Color(0xAAF0F8FF)),
              ),

            const SizedBox(height: 40),

            // How to play hint
            const Text(
              'Tap to jump  •  Hold for higher jumps',
              style: TextStyle(fontSize: 14, color: Color(0x88A7D7F5)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0A1628),
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}
