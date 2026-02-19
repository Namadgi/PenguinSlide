import 'package:flame/components.dart';
import 'package:flutter/painting.dart';
import '../penguin_game.dart';

/// Scrolling ice surface that tiles horizontally at game speed.
class Ground extends PositionComponent with HasGameRef<PenguinGame> {
  static const double groundHeight = 60.0;
  static const double groundY =
      500.0; // Aligns with Player.groundY (feet level)

  // Two segments for seamless scrolling
  double _scrollOffset = 0;

  Ground()
    : super(
        size: Vector2(800, groundHeight), // Will be resized to game width
        position: Vector2(0, groundY),
      );

  @override
  Future<void> onLoad() async {
    size.x = gameRef.size.x * 2; // Two screen widths for seamless tiling
  }

  @override
  void render(Canvas canvas) {
    final screenWidth = gameRef.size.x;

    // Draw ice ground with gradient
    final groundPaint = Paint()
      ..shader =
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFB8E4F0), // Light ice
              Color(0xFF89CFF0), // Deeper ice
            ],
          ).createShader(
            Rect.fromLTWH(-_scrollOffset, 0, screenWidth, groundHeight),
          );

    canvas.drawRect(
      Rect.fromLTWH(-_scrollOffset, 0, screenWidth * 2, groundHeight),
      groundPaint,
    );

    // Draw surface line
    final linePaint = Paint()
      ..color = const Color(0xFFF0F8FF)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(-_scrollOffset, 0),
      Offset(-_scrollOffset + screenWidth * 2, 0),
      linePaint,
    );

    // Draw some snow tufts for visual interest
    final snowPaint = Paint()..color = const Color(0xDDF0F8FF);
    for (int i = 0; i < 20; i++) {
      final x = (i * 97.0 + 30) % (screenWidth * 2) - _scrollOffset;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 8), width: 20, height: 6),
        snowPaint,
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameRef.isGameRunning) {
      _scrollOffset += gameRef.gameSpeed * dt;
      // Reset scroll to prevent precision loss
      if (_scrollOffset >= gameRef.size.x) {
        _scrollOffset -= gameRef.size.x;
      }
    }
  }

  void reset() {
    _scrollOffset = 0;
  }
}
