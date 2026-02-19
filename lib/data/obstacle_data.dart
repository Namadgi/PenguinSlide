/// Data definitions for all obstacle types in Penguin Slide.
///
/// Each obstacle has specific dimensions, speed modifiers, and unlock distances
/// as defined in the game design document.

enum ObstacleType { iceChunk, snowdrift, seal, iceCrack, orca }

class ObstacleData {
  final ObstacleType type;
  final String name;
  final double height;
  final double width;
  final double speedMultiplier;
  final double unlockDistance; // meters before this obstacle type appears
  final String emoji; // Placeholder until sprites are ready

  const ObstacleData({
    required this.type,
    required this.name,
    required this.height,
    required this.width,
    required this.speedMultiplier,
    required this.unlockDistance,
    required this.emoji,
  });
}

const List<ObstacleData> allObstacles = [
  ObstacleData(
    type: ObstacleType.iceChunk,
    name: 'Ice Chunk',
    height: 50,
    width: 60,
    speedMultiplier: 1.0,
    unlockDistance: 0,
    emoji: '❄️',
  ),
  ObstacleData(
    type: ObstacleType.snowdrift,
    name: 'Snowdrift',
    height: 90,
    width: 50,
    speedMultiplier: 1.0,
    unlockDistance: 100,
    emoji: '🌨️',
  ),
  ObstacleData(
    type: ObstacleType.seal,
    name: 'Seal',
    height: 70,
    width: 70,
    speedMultiplier: 1.2,
    unlockDistance: 200,
    emoji: '🦭',
  ),
  ObstacleData(
    type: ObstacleType.iceCrack,
    name: 'Ice Crack',
    height: 10, // Flat gap — height is minimal
    width: 100,
    speedMultiplier: 1.0,
    unlockDistance: 300,
    emoji: '🕳️',
  ),
  ObstacleData(
    type: ObstacleType.orca,
    name: 'Orca',
    height: 120,
    width: 90,
    speedMultiplier: 1.0,
    unlockDistance: 500,
    emoji: '🐋',
  ),
];
