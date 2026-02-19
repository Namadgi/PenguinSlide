import 'package:flutter/material.dart';
import '../../game/penguin_game.dart';

/// In-game HUD overlay showing score, distance, combo, and pause button.
class HudOverlay extends StatefulWidget {
  final PenguinGame game;

  const HudOverlay({super.key, required this.game});

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _GameNotifier(widget.game),
      builder: (context, child) {
        final score = widget.game.scoreManager.score;
        final distance = widget.game.scoreManager.distanceMeters;
        final combo = widget.game.scoreManager.comboMultiplier;
        final clears = widget.game.scoreManager.consecutiveClears;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Stack(
              children: [
                // Score (top-left)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$score',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFF0F8FF),
                          shadows: [
                            Shadow(
                              color: Color(0x88000000),
                              blurRadius: 4,
                              offset: Offset(1, 1),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Distance (top-right)
                Positioned(
                  top: 0,
                  right: 40, // Leave room for pause button
                  child: Text(
                    '${distance}m',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xAAF0F8FF),
                    ),
                  ),
                ),

                // Pause button (top-right corner)
                Positioned(
                  top: -4,
                  right: -4,
                  child: IconButton(
                    onPressed: () => widget.game.pauseGame(),
                    icon: const Icon(
                      Icons.pause_circle_outline,
                      color: Color(0xAAF0F8FF),
                      size: 32,
                    ),
                  ),
                ),

                // Combo counter (bottom-centre)
                if (clears >= 3)
                  Positioned(
                    bottom: 40,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _comboColor(combo).withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _comboColor(combo),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${combo}x COMBO  🔥 $clears',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _comboColor(combo),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _comboColor(double multiplier) {
    if (multiplier >= 3.0) return const Color(0xFFFFD700); // Gold
    if (multiplier >= 2.0) return const Color(0xFF2DD881); // Green
    if (multiplier >= 1.5) return const Color(0xFF00CED1); // Cyan
    return const Color(0xFFA7D7F5); // Ice blue
  }
}

/// A simple Listenable that ticks every frame to rebuild the HUD.
class _GameNotifier extends ChangeNotifier implements Listenable {
  final PenguinGame game;
  _GameNotifier(this.game) {
    // Rebuild HUD at ~10 FPS for performance
    _startTicking();
  }

  void _startTicking() {
    Future.delayed(const Duration(milliseconds: 100), () {
      notifyListeners();
      if (game.isGameRunning) {
        _startTicking();
      }
    });
  }
}
