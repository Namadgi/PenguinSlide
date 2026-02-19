/// Data definitions for all power-up types in Penguin Slide.

enum PowerUpType { iceShield, fishMagnet, rocketBoost, slowMotion }

class PowerUpData {
  final PowerUpType type;
  final String name;
  final double duration; // seconds
  final String description;
  final double spawnRate; // percentage chance when spawning
  final String emoji;

  const PowerUpData({
    required this.type,
    required this.name,
    required this.duration,
    required this.description,
    required this.spawnRate,
    required this.emoji,
  });
}

const List<PowerUpData> allPowerUps = [
  PowerUpData(
    type: PowerUpType.iceShield,
    name: 'Ice Shield',
    duration: 5.0,
    description: 'Invincibility - pass through obstacles',
    spawnRate: 0.10,
    emoji: '🛡️',
  ),
  PowerUpData(
    type: PowerUpType.fishMagnet,
    name: 'Fish Magnet',
    duration: 8.0,
    description: 'Auto-collect nearby fish within 100px',
    spawnRate: 0.20,
    emoji: '🧲',
  ),
  PowerUpData(
    type: PowerUpType.rocketBoost,
    name: 'Rocket Boost',
    duration: 5.0,
    description: 'Double speed, invincible',
    spawnRate: 0.12,
    emoji: '🚀',
  ),
  PowerUpData(
    type: PowerUpType.slowMotion,
    name: 'Slow-Motion',
    duration: 6.0,
    description: '50% game speed for easier timing',
    spawnRate: 0.15,
    emoji: '⏱️',
  ),
];
