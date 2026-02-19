import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import '../penguin_game.dart';
import 'obstacle.dart';

/// Animation states for the penguin character.
enum PenguinState { idle, jump, land, dead }

/// The player-controlled penguin with sprite-based animations.
///
/// Extends [PositionComponent] so Flame's collision system can resolve its
/// world-space position. The hitbox sits directly on this component.
class Player extends PositionComponent
    with HasGameRef<PenguinGame>, CollisionCallbacks {
  // ── Position constants ──
  static const double groundY = 500; // Y when standing on ground (feet level)
  static const double startX = 80;

  // ── Physics constants ──
  static const double gravity = 1200.0;
  static const double tapJumpVelocity = -480.0;
  static const double maxHoldJumpVelocity = -680.0;
  static const double holdJumpBuildRate = -800.0;

  // ── State ──
  Vector2 velocity = Vector2.zero();
  bool isOnGround = true;
  bool isDead = false;
  bool isInvincible = false; // Set by power-ups (Ice Shield / Rocket Boost)

  bool _isHolding = false;

  // ── Sprite sizes ──
  static const double spriteWidth = 64;
  static const double spriteHeight = 64;

  // ── Sprite animation ──
  late SpriteAnimationGroupComponent<PenguinState> _animComponent;
  PenguinState _currentState = PenguinState.idle;

  Player()
    : super(
        position: Vector2(startX, groundY),
        size: Vector2(spriteWidth, spriteHeight),
        anchor: Anchor.bottomCenter,
      );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Load sprite animations from image assets
    final idle = await _loadAnim(
      [
        'penguin_idle_01.png',
        'penguin_idle_02.png',
        'penguin_idle_03.png',
        'penguin_idle_04.png',
      ],
      stepTime: 0.1, // 10 FPS
      loop: true,
    );

    final jump = await _loadAnim(
      ['penguin_jump_01.png', 'penguin_jump_02.png', 'penguin_jump_03.png'],
      stepTime: 0.12, // ~8 FPS, play once
      loop: false,
    );

    final land = await _loadAnim(
      ['penguin_land_01.png', 'penguin_land_02.png'],
      stepTime: 0.1,
      loop: false,
    );

    // Dead state: single static frame
    final deadSprite = await gameRef.loadSprite('player/penguin.png');
    final dead = SpriteAnimation.spriteList([
      deadSprite,
    ], stepTime: double.infinity);

    _animComponent = SpriteAnimationGroupComponent<PenguinState>(
      animations: {
        PenguinState.idle: idle,
        PenguinState.jump: jump,
        PenguinState.land: land,
        PenguinState.dead: dead,
      },
      current: PenguinState.idle,
      size: Vector2(spriteWidth, spriteHeight),
    );
    add(_animComponent);

    // Hitbox sits directly on this PositionComponent so Flame can resolve
    // world-space position for collision detection.
    add(
      RectangleHitbox(
        size: Vector2(spriteWidth * 0.6, spriteHeight * 0.8),
        position: Vector2(spriteWidth * 0.2, spriteHeight * 0.1),
      ),
    );
  }

  /// Helper: load a list of frame filenames into a SpriteAnimation.
  Future<SpriteAnimation> _loadAnim(
    List<String> filenames, {
    required double stepTime,
    required bool loop,
  }) async {
    final sprites = <Sprite>[];
    for (final f in filenames) {
      sprites.add(await gameRef.loadSprite('player/$f'));
    }
    return SpriteAnimation.spriteList(sprites, stepTime: stepTime, loop: loop);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isDead) return;

    // ── Hold-jump charging ──
    if (_isHolding && !isOnGround) {
      velocity.y += holdJumpBuildRate * dt;
      velocity.y = velocity.y.clamp(maxHoldJumpVelocity, double.infinity);
    }

    // ── Gravity ──
    velocity.y += gravity * dt;
    position.y += velocity.y * dt;

    // ── Ground collision ──
    if (position.y >= groundY) {
      position.y = groundY;
      velocity.y = 0;

      if (!isOnGround) {
        isOnGround = true;
        _setAnimState(PenguinState.land);

        // After land animation finishes, return to idle
        Future.delayed(const Duration(milliseconds: 200), () {
          if (isOnGround && !isDead) {
            _setAnimState(PenguinState.idle);
          }
        });
      }
    }
  }

  // ── Collision ──

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    // Hit an obstacle → die
    if (other is Obstacle || other.parent is Obstacle) {
      gameRef.onPlayerHit();
    }
  }

  // ── Input ──

  void onTapDown() {
    if (isDead) return;
    if (!isOnGround) return;

    isOnGround = false;
    _isHolding = true;
    velocity.y = tapJumpVelocity;

    _setAnimState(PenguinState.jump);
  }

  void onTapUp() {
    _isHolding = false;
  }

  // ── Animation state management ──

  void _setAnimState(PenguinState state) {
    if (_currentState == state) return;
    _currentState = state;
    _animComponent.current = state;
  }

  // ── Lifecycle ──

  void die() {
    isDead = true;
    velocity = Vector2.zero();
    _setAnimState(PenguinState.dead);
  }

  void reset() {
    position = Vector2(startX, groundY);
    velocity = Vector2.zero();
    isOnGround = true;
    isDead = false;
    isInvincible = false;
    _isHolding = false;
    _setAnimState(PenguinState.idle);
  }
}
