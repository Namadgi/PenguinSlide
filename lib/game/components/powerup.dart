import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../../data/powerup_data.dart';
import '../penguin_game.dart';
import 'player.dart';

/// A collectible power-up that scrolls left and triggers an effect on pickup.
///
/// Extends [PositionComponent] so Flame's collision detection can resolve
/// world-space position for hitboxes. On collision with the player, activates
/// the power-up through [PenguinGame.powerUpManager] and removes itself.
class PowerUp extends PositionComponent
    with HasGameRef<PenguinGame>, CollisionCallbacks {
  final PowerUpData data;
  bool _collected = false;

  /// FPS per power-up type (from design READMEs).
  static const Map<PowerUpType, double> _fps = {
    PowerUpType.iceShield: 9.0, // 8-10
    PowerUpType.fishMagnet: 11.0, // 10-12
    PowerUpType.rocketBoost: 15.0, // 14-16
    PowerUpType.slowMotion: 7.0, // 6-8
  };

  /// Sprite path prefix per type.
  static const Map<PowerUpType, String> _pathPrefix = {
    PowerUpType.iceShield: 'powerups/ice_shield/ice_shield',
    PowerUpType.fishMagnet: 'powerups/fish_magnet/fish_magnet',
    PowerUpType.rocketBoost: 'powerups/rocket_boost/rocket_boost',
    PowerUpType.slowMotion: 'powerups/slow_motion/slow_motion',
  };

  PowerUp({required this.data})
    : super(size: Vector2(48, 48), anchor: Anchor.bottomCenter);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Add hitbox directly on this PositionComponent
    add(RectangleHitbox(size: Vector2(40, 40), position: Vector2(4, 4)));

    final prefix = _pathPrefix[data.type]!;
    final fps = _fps[data.type]!;

    // Load 4-frame pickup animation
    final frames = <Sprite>[];
    for (int i = 1; i <= 4; i++) {
      frames.add(await gameRef.loadSprite('${prefix}_0$i.png'));
    }

    final anim = SpriteAnimation.spriteList(
      frames,
      stepTime: 1.0 / fps,
      loop: true,
    );

    // Child uses default topLeft anchor — parent handles world positioning
    add(SpriteAnimationComponent(animation: anim, size: Vector2(48, 48)));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!gameRef.isGameRunning || _collected) return;

    // Scroll left at game speed — uses PositionComponent.position directly
    position.x -= gameRef.gameSpeed * dt;

    // Remove when off-screen
    if (position.x < -100) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (_collected) return;

    // Check if collided with the player
    if (other is Player || other.parent is Player) {
      _collected = true;
      gameRef.powerUpManager.activate(data);
      removeFromParent();
    }
  }
}
