import 'package:flutter/material.dart';
import '../../game/penguin_game.dart';

/// Pause menu overlay.
class PauseMenu extends StatelessWidget {
  final PenguinGame game;

  const PauseMenu({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xCC0A1628),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 48),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF0A3D62),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x55A7D7F5), width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'PAUSED',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFF0F8FF),
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 32),

              _PauseButton(
                label: '▶  RESUME',
                color: const Color(0xFF2DD881),
                onTap: () => game.resumeGame(),
              ),
              const SizedBox(height: 12),
              _PauseButton(
                label: '🏠  MAIN MENU',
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

class _PauseButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PauseButton({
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
