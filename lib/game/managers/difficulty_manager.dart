import 'package:flame/components.dart';
import '../penguin_game.dart';

/// Manages difficulty progression — speed scaling over distance.
///
/// Speed curve from design doc:
///   0m   → 1.0× → 250 px/s
///   200m → 1.2× → 300 px/s
///   400m → 1.4× → 350 px/s
///   600m → 1.5× → 375 px/s
///   800m → 1.6× → 400 px/s (max)
class DifficultyManager extends Component with HasGameRef<PenguinGame> {
  static const double baseSpeed = 250.0;
  static const double maxSpeed = 400.0;
  static const double maxSpeedDistance = 800.0; // meters

  double get currentSpeed {
    final distance = gameRef.scoreManager.distanceMeters.toDouble();
    if (distance >= maxSpeedDistance) return maxSpeed;

    // Smooth interpolation along the speed curve
    final t = (distance / maxSpeedDistance).clamp(0.0, 1.0);
    return baseSpeed + (maxSpeed - baseSpeed) * t;
  }
}
