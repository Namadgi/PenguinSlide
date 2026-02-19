import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../data/obstacle_data.dart';
import '../penguin_game.dart';
import 'player.dart';

/// An obstacle or enemy that scrolls from right to left.
///
/// Extends [PositionComponent] so Flame's collision detection can resolve
/// world-space position for hitboxes. The hitbox sits directly on this
/// component, while the visual sprite/animation is a child that renders
/// at the same position.
class Obstacle extends PositionComponent
    with HasGameRef<PenguinGame>, CollisionCallbacks {
  final ObstacleData data;
  bool _scored = false;

  static final Random _rand = Random();

  Obstacle({required this.data})
    : super(
        size: Vector2(data.width, data.height),
        anchor: Anchor.bottomCenter,
      );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Add hitbox directly on this PositionComponent
    add(
      RectangleHitbox(
        size: Vector2(data.width * 0.7, data.height * 0.85),
        position: Vector2(data.width * 0.15, data.height * 0.075),
      ),
    );

    await _buildVisual();
  }

  Future<void> _buildVisual() async {
    final displaySize = Vector2(data.width, data.height);

    switch (data.type) {
      case ObstacleType.iceChunk:
        final variant = _rand.nextInt(3) + 1; // 1, 2, or 3
        final sprite = await gameRef.loadSprite(
          'obstacles/ice_chunk/ice_chunk_v$variant.png',
        );
        add(SpriteComponent(sprite: sprite, size: displaySize));
        break;

      case ObstacleType.snowdrift:
        final variant = _rand.nextInt(3) + 1;
        final sprite = await gameRef.loadSprite(
          'obstacles/snowdrift/snowdrift_v$variant.png',
        );
        add(SpriteComponent(sprite: sprite, size: displaySize));
        break;

      case ObstacleType.iceCrack:
        final sprite = await gameRef.loadSprite(
          'obstacles/ice_crack/ice_crack.png',
        );
        add(SpriteComponent(sprite: sprite, size: displaySize));
        break;

      case ObstacleType.seal:
        // Animated seal: 4-frame waddle cycle at 9 FPS
        final frames = <Sprite>[];
        for (int i = 1; i <= 4; i++) {
          frames.add(
            await gameRef.loadSprite('enemies/seal/seal_waddle_cycle_0$i.png'),
          );
        }
        final anim = SpriteAnimation.spriteList(
          frames,
          stepTime: 1.0 / 9,
          loop: true,
        );
        add(SpriteAnimationComponent(animation: anim, size: displaySize));
        break;

      case ObstacleType.orca:
        // Animated orca: 8-frame breach sequence at 11 FPS
        final frames = <Sprite>[];
        for (int i = 1; i <= 8; i++) {
          frames.add(
            await gameRef.loadSprite('enemies/orca/orca_breach_0$i.png'),
          );
        }
        final anim = SpriteAnimation.spriteList(
          frames,
          stepTime: 1.0 / 11,
          loop: true,
        );
        add(SpriteAnimationComponent(animation: anim, size: displaySize));
        break;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!gameRef.isGameRunning) return;

    // Scroll left at game speed — PositionComponent.position is used directly
    position.x -= gameRef.gameSpeed * dt * data.speedMultiplier;

    // Remove when off-screen
    if (position.x < -data.width - 50) {
      removeFromParent();
    }

    // Score when obstacle is behind player
    if (!_scored && position.x + data.width < Player.startX) {
      _scored = true;
      gameRef.scoreManager.onObstacleCleared();
    }
  }
}
