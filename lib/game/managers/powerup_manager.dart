import 'package:flame/components.dart';
import '../../data/powerup_data.dart';
import '../penguin_game.dart';

/// Manages the currently active power-up effect.
///
/// Only one power-up can be active at a time. Collecting a new one replaces
/// the current effect. The manager:
/// - Tracks remaining duration
/// - Applies / removes gameplay modifiers (speed, invincibility)
/// - Can be queried by the HUD for timer display
class PowerUpManager extends Component with HasGameRef<PenguinGame> {
  PowerUpData? _activePowerUp;
  double _remainingTime = 0;

  /// The currently active power-up (null if none).
  PowerUpData? get activePowerUp => _activePowerUp;

  /// Remaining duration in seconds.
  double get remainingTime => _remainingTime;

  /// Whether a power-up is currently active.
  bool get isActive => _activePowerUp != null;

  /// Activate a power-up. Replaces any currently active power-up.
  void activate(PowerUpData data) {
    // Deactivate previous if any
    if (_activePowerUp != null) {
      _deactivateEffect();
    }

    _activePowerUp = data;
    _remainingTime = data.duration;
    _applyEffect(data);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!gameRef.isGameRunning || _activePowerUp == null) return;

    _remainingTime -= dt;
    if (_remainingTime <= 0) {
      _deactivateEffect();
      _activePowerUp = null;
      _remainingTime = 0;
    }
  }

  void _applyEffect(PowerUpData data) {
    switch (data.type) {
      case PowerUpType.iceShield:
        gameRef.player.isInvincible = true;
        break;
      case PowerUpType.fishMagnet:
        // Fish magnet auto-collects nearby fish — handled in score/fish logic
        break;
      case PowerUpType.rocketBoost:
        gameRef.player.isInvincible = true;
        gameRef.speedMultiplier = 2.0;
        break;
      case PowerUpType.slowMotion:
        gameRef.speedMultiplier = 0.5;
        break;
    }
  }

  void _deactivateEffect() {
    if (_activePowerUp == null) return;

    switch (_activePowerUp!.type) {
      case PowerUpType.iceShield:
        gameRef.player.isInvincible = false;
        break;
      case PowerUpType.fishMagnet:
        break;
      case PowerUpType.rocketBoost:
        gameRef.player.isInvincible = false;
        gameRef.speedMultiplier = 1.0;
        break;
      case PowerUpType.slowMotion:
        gameRef.speedMultiplier = 1.0;
        break;
    }
  }

  void reset() {
    if (_activePowerUp != null) {
      _deactivateEffect();
    }
    _activePowerUp = null;
    _remainingTime = 0;
  }
}
