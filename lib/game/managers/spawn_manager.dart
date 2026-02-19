import 'dart:math';
import 'package:flame/components.dart';
import '../../data/obstacle_data.dart';
import '../../data/powerup_data.dart';
import '../components/obstacle.dart';
import '../components/powerup.dart';
import '../components/player.dart';
import '../penguin_game.dart';

/// Manages obstacle and power-up spawning based on distance, difficulty,
/// and spacing rules.
class SpawnManager extends Component with HasGameRef<PenguinGame> {
  final Random _random = Random();

  // Spacing constants from design doc
  static const double initialMinSpacing = 450;
  static const double initialMaxSpacing = 650;
  static const double absoluteMinSpacing = 350;
  static const double spacingVariance = 60;

  // Power-up spacing
  static const double minPowerUpSpacing = 800; // Min distance between power-ups
  double _distanceSinceLastPowerUp = 0;

  double _distanceToNextSpawn = 500; // Distance in pixels until next spawn

  @override
  void update(double dt) {
    super.update(dt);
    if (!gameRef.isGameRunning) return;

    final moved = gameRef.gameSpeed * dt;
    _distanceToNextSpawn -= moved;
    _distanceSinceLastPowerUp += moved;

    if (_distanceToNextSpawn <= 0) {
      _spawnObstacle();
      _maybeSpawnPowerUp();
      _scheduleNextSpawn();
    }
  }

  void _spawnObstacle() {
    final currentDistance = gameRef.scoreManager.distanceMeters;

    // Filter to obstacles unlocked at current distance
    final available = allObstacles
        .where((o) => o.unlockDistance <= currentDistance)
        .toList();

    if (available.isEmpty) return;

    // Pick a random obstacle from available types
    final data = available[_random.nextInt(available.length)];

    final obstacle = Obstacle(data: data);
    // Position at right edge of screen, on the ground
    obstacle.position = Vector2(gameRef.size.x + 50, Player.groundY);

    gameRef.add(obstacle);
  }

  void _maybeSpawnPowerUp() {
    // Don't spawn too close to another power-up
    if (_distanceSinceLastPowerUp < minPowerUpSpacing) return;

    // Don't spawn if a power-up is already active
    if (gameRef.powerUpManager.isActive) return;

    // Use combined spawn rates: roll once, pick type based on weighted rates
    final roll = _random.nextDouble();
    double cumulative = 0;

    for (final pu in allPowerUps) {
      cumulative += pu.spawnRate;
      if (roll < cumulative) {
        _spawnPowerUp(pu);
        _distanceSinceLastPowerUp = 0;
        return;
      }
    }
  }

  void _spawnPowerUp(PowerUpData data) {
    final powerUp = PowerUp(data: data);
    // Position at right edge, slightly above ground for visibility
    powerUp.position = Vector2(gameRef.size.x + 80, Player.groundY - 10);
    gameRef.add(powerUp);
  }

  void _scheduleNextSpawn() {
    // Decrease spacing as game speeds up
    final speedFraction = (gameRef.gameSpeed - 250) / (400 - 250); // 0 to 1
    final minSpacing =
        initialMinSpacing -
        (initialMinSpacing - absoluteMinSpacing) * speedFraction;
    final maxSpacing =
        initialMaxSpacing -
        (initialMaxSpacing - absoluteMinSpacing) * speedFraction;

    _distanceToNextSpawn =
        minSpacing +
        _random.nextDouble() * (maxSpacing - minSpacing) +
        (_random.nextDouble() - 0.5) * 2 * spacingVariance;
  }

  void reset() {
    _distanceToNextSpawn = 500;
    _distanceSinceLastPowerUp = 0;
  }
}
