import 'dart:ui';
import 'package:flame/components.dart';
import '../penguin_game.dart';

/// 4-layer parallax background with sprite-based images.
///
/// Layers (bottom to top):
///   1. Sky gradient — slowest scroll (0.1×)
///   2. Far icebergs — 0.4× scroll
///   3. Mid ice shelf / path — 1.0× scroll
///   4. Snow overlay — 1.1× (slightly faster than ground for depth)
///
/// Each layer tiles horizontally using two copies of the sprite to create
/// seamless scrolling. Falls back to solid colour fills if the sprite images
/// haven't been copied yet.
class Background extends Component with HasGameRef<PenguinGame> {
  // Per-layer scroll state
  final List<_BgLayer> _layers = [];
  bool _loaded = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    try {
      _layers.addAll([
        await _BgLayer.load(
          gameRef,
          'backgrounds/layers/sky_gradient.png',
          0.1,
        ),
        await _BgLayer.load(
          gameRef,
          'backgrounds/layers/iceberg_layer.png',
          0.4,
        ),
        await _BgLayer.load(gameRef, 'backgrounds/layers/path_layer.png', 1.0),
        await _BgLayer.load(gameRef, 'backgrounds/layers/snow_layer.png', 1.1),
      ]);
      _loaded = true;
    } catch (_) {
      // Sprites not available yet — will draw fallback colours
      _loaded = false;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_loaded || !gameRef.isGameRunning) return;

    final speed = gameRef.gameSpeed;
    for (final layer in _layers) {
      layer.update(dt, speed, gameRef.size);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (_loaded) {
      for (final layer in _layers) {
        layer.render(canvas, gameRef.size);
      }
    } else {
      // Fallback: solid gradient background
      final rect = Rect.fromLTWH(0, 0, gameRef.size.x, gameRef.size.y);
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF0A1628), const Color(0xFF1A5276)],
      );
      canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
    }
  }

  void reset() {
    for (final layer in _layers) {
      layer.offset = 0;
    }
  }
}

/// A single scrolling background layer.
class _BgLayer {
  final Image image;
  final double speedMultiplier;
  double offset = 0;

  _BgLayer(this.image, this.speedMultiplier);

  static Future<_BgLayer> load(
    PenguinGame game,
    String path,
    double speedMult,
  ) async {
    final image = await game.images.load(path);
    return _BgLayer(image, speedMult);
  }

  void update(double dt, double gameSpeed, Vector2 screenSize) {
    offset += gameSpeed * speedMultiplier * dt;
    // Wrap offset to prevent floating-point drift
    if (image.width > 0) {
      final scaledWidth = screenSize.x; // We scale image to fit screen width
      if (offset >= scaledWidth) {
        offset -= scaledWidth;
      }
    }
  }

  void render(Canvas canvas, Vector2 screenSize) {
    final sw = screenSize.x;
    final sh = screenSize.y;

    // Scale image to fill screen width, anchor to bottom
    final imgW = image.width.toDouble();
    final imgH = image.height.toDouble();
    final scale = sw / imgW;
    final scaledH = imgH * scale;
    final dy = sh - scaledH; // Bottom-aligned

    // Draw two copies for seamless tiling
    final srcRect = Rect.fromLTWH(0, 0, imgW, imgH);
    final dst1 = Rect.fromLTWH(-offset, dy, sw, scaledH);
    final dst2 = Rect.fromLTWH(sw - offset, dy, sw, scaledH);

    canvas.drawImageRect(image, srcRect, dst1, Paint());
    canvas.drawImageRect(image, srcRect, dst2, Paint());
  }
}

/// Needed for the fallback gradient — normal Dart LinearGradient.
class LinearGradient {
  final Alignment begin;
  final Alignment end;
  final List<Color> colors;

  const LinearGradient({
    required this.begin,
    required this.end,
    required this.colors,
  });

  Shader createShader(Rect rect) {
    return Gradient.linear(
      Offset(
        rect.left + (begin.x + 1) / 2 * rect.width,
        rect.top + (begin.y + 1) / 2 * rect.height,
      ),
      Offset(
        rect.left + (end.x + 1) / 2 * rect.width,
        rect.top + (end.y + 1) / 2 * rect.height,
      ),
      colors,
    );
  }
}

/// Simple alignment stand-in for the gradient helper.
class Alignment {
  final double x, y;
  const Alignment(this.x, this.y);
  static const topCenter = Alignment(0, -1);
  static const bottomCenter = Alignment(0, 1);
}
