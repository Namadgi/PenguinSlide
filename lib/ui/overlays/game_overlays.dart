import 'package:flutter/material.dart';
import '../../game/penguin_game.dart';

/// Main menu overlay with logo, play button, and high score display.
///
/// Uses sprite image assets when available (logo, buttons, background),
/// falling back to styled text if images haven't been copied yet.
class MainMenu extends StatelessWidget {
  final PenguinGame game;

  const MainMenu({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background
        _tryImage(
          'assets/images/ui/main/main_background.png',
          fallback: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A1628), Color(0xFF0A3D62)],
              ),
            ),
          ),
        ),

        // Content
        SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),

                // Logo
                _tryImageWidget(
                  'assets/images/ui/main/logo.png',
                  width: 280,
                  height: 150,
                  fallback: Column(
                    children: const [
                      Text('🐧', style: TextStyle(fontSize: 72)),
                      SizedBox(height: 8),
                      Text(
                        'PENGUIN SLIDE',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFF0F8FF),
                          letterSpacing: 4,
                          shadows: [
                            Shadow(color: Color(0xFF2DD881), blurRadius: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 44),

                // High score
                if (game.scoreManager.highScore > 0) ...[
                  _tryImageWidget(
                    'assets/images/ui/main/best_score.png',
                    width: 140,
                    height: 36,
                    fallback: const Text(
                      'BEST SCORE',
                      style: TextStyle(fontSize: 14, color: Color(0xAAA7D7F5)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${game.scoreManager.highScore}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFF0F8FF),
                    ),
                  ),
                  const SizedBox(height: 34),
                ],

                // Play button
                _ImageButton(
                  imagePath: 'assets/images/ui/main/play_button.png',
                  label: '▶  PLAY',
                  color: const Color(0xFF2DD881),
                  width: 200,
                  height: 56,
                  onTap: () {
                    game.audioManager.playUiClick();
                    game.startGame();
                  },
                ),
                const SizedBox(height: 42),

                // How to play hint
                const Text(
                  'Tap to jump  •  Hold for higher jumps',
                  style: TextStyle(fontSize: 14, color: Color(0x88A7D7F5)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// HUD overlay showing score, pause button, and power-up timer.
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
        final combo = widget.game.scoreManager.comboMultiplier;
        final clears = widget.game.scoreManager.consecutiveClears;
        final pu = widget.game.powerUpManager;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
            child: Stack(
              children: [
                // Score (top-left)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _tryImageWidget(
                        'assets/images/ui/play/score.png',
                        width: 70,
                        height: 22,
                        fallback: const Text(
                          'SCORE',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xAAA7D7F5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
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

                // Pause button (top-right corner)
                Positioned(
                  top: -4,
                  right: -4,
                  child: GestureDetector(
                    onTap: () {
                      widget.game.audioManager.playUiClick();
                      widget.game.pauseGame();
                    },
                    child: _tryImageWidget(
                      'assets/images/ui/play/pause_button.png',
                      width: 44,
                      height: 44,
                      fallback: const Icon(
                        Icons.pause_circle_outline,
                        color: Color(0xAAF0F8FF),
                        size: 36,
                      ),
                    ),
                  ),
                ),

                // Power-up timer
                if (pu.isActive)
                  Positioned(
                    top: 60,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x44000000),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            pu.activePowerUp!.emoji,
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${pu.remainingTime.ceil()}s',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF0F8FF),
                            ),
                          ),
                        ],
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
    if (multiplier >= 3.0) return const Color(0xFFFFD700);
    if (multiplier >= 2.0) return const Color(0xFF2DD881);
    if (multiplier >= 1.5) return const Color(0xFF00CED1);
    return const Color(0xFFA7D7F5);
  }
}

/// Game over overlay with score, buttons, and sprite assets.
class GameOverOverlay extends StatelessWidget {
  final PenguinGame game;

  const GameOverOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final score = game.scoreManager.score;
    final highScore = game.scoreManager.highScore;
    final isNewRecord = game.scoreManager.isNewHighScore;
    final distance = game.scoreManager.distanceMeters;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Semi-transparent background
        _tryImage(
          'assets/images/ui/game_over/game_over_background.png',
          fallback: Container(color: const Color(0xCC0A1628)),
        ),

        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xEE0A3D62),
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
                // Game Over logo
                _tryImageWidget(
                  'assets/images/ui/game_over/logo_game_over.png',
                  width: 220,
                  height: 130,
                  fallback: const Text(
                    'GAME OVER',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFF0F8FF),
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Score
                Text(
                  '$score',
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2DD881),
                  ),
                ),
                Text(
                  '${distance}m',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xAAA7D7F5),
                  ),
                ),
                const SizedBox(height: 12),

                // New record badge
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

                const SizedBox(height: 28),

                // Retry button
                _ImageButton(
                  imagePath: 'assets/images/ui/game_over/retry_button.png',
                  label: '🔄  RETRY',
                  color: const Color(0xFF2DD881),
                  width: double.infinity,
                  height: 50,
                  onTap: () {
                    game.audioManager.playUiClick();
                    game.startGame();
                  },
                ),
                const SizedBox(height: 12),

                // Menu button
                _ImageButton(
                  imagePath: 'assets/images/ui/game_over/menu_button.png',
                  label: '🏠  MENU',
                  color: const Color(0xFFA7D7F5),
                  width: double.infinity,
                  height: 50,
                  onTap: () {
                    game.audioManager.playUiClick();
                    game.goToMainMenu();
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Pause menu overlay.
class PauseMenu extends StatelessWidget {
  final PenguinGame game;

  const PauseMenu({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Semi-transparent background
        _tryImage(
          'assets/images/ui/continue/continue_background.png',
          fallback: Container(color: const Color(0xCC0A1628)),
        ),

        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 48),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: const Color(0xEE0A3D62),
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

                _ImageButton(
                  imagePath: 'assets/images/ui/continue/continue_button.png',
                  label: '▶  RESUME',
                  color: const Color(0xFF2DD881),
                  width: double.infinity,
                  height: 50,
                  onTap: () {
                    game.audioManager.playUiClick();
                    game.resumeGame();
                  },
                ),
                const SizedBox(height: 12),
                _ImageButton(
                  imagePath: null,
                  label: '🏠  MAIN MENU',
                  color: const Color(0xFFA7D7F5),
                  width: double.infinity,
                  height: 50,
                  onTap: () {
                    game.audioManager.playUiClick();
                    game.goToMainMenu();
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Shared helpers ───

/// Try to display an image from assets. If the image doesn't exist, show the fallback.
Widget _tryImage(String assetPath, {required Widget fallback}) {
  return Image.asset(
    assetPath,
    fit: BoxFit.cover,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: (context, error, stackTrace) => fallback,
  );
}

/// Try to display an image widget at specific size, with fallback.
Widget _tryImageWidget(
  String assetPath, {
  required double width,
  required double height,
  required Widget fallback,
}) {
  return Image.asset(
    assetPath,
    width: width,
    height: height,
    fit: BoxFit.contain,
    errorBuilder: (context, error, stackTrace) => fallback,
  );
}

/// A button that tries to use an image, falling back to a styled text button.
class _ImageButton extends StatefulWidget {
  final String? imagePath;
  final String label;
  final Color color;
  final double width;
  final double height;
  final VoidCallback onTap;

  const _ImageButton({
    required this.imagePath,
    required this.label,
    required this.color,
    required this.width,
    required this.height,
    required this.onTap,
  });

  @override
  State<_ImageButton> createState() => _ImageButtonState();
}

class _ImageButtonState extends State<_ImageButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: widget.imagePath != null
            ? Image.asset(
                widget.imagePath!,
                width: widget.width == double.infinity ? null : widget.width,
                height: widget.height,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => _fallbackButton(),
              )
            : _fallbackButton(),
      ),
    );
  }

  Widget _fallbackButton() {
    return Container(
      width: widget.width,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.color.withValues(alpha: 0.5)),
      ),
      child: Center(
        child: Text(
          widget.label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: widget.color,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

/// Simple Listenable that ticks every frame to rebuild the HUD.
class _GameNotifier extends ChangeNotifier implements Listenable {
  final PenguinGame game;
  _GameNotifier(this.game) {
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
