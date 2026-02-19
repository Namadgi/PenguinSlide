import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'components/background.dart';
import 'components/ground.dart';
import 'components/obstacle.dart';
import 'components/player.dart';
import 'components/powerup.dart';
import 'managers/audio_manager.dart';
import 'managers/difficulty_manager.dart';
import 'managers/powerup_manager.dart';
import 'managers/score_manager.dart';
import 'managers/spawn_manager.dart';

/// Main game class for Penguin Slide.
///
/// Manages game state, input, component lifecycle, and overlay switching.
/// Integrates all managers: score, difficulty, spawn, and power-up.
class PenguinGame extends FlameGame with TapCallbacks, HasCollisionDetection {
  // ── Components ──
  late Player player;
  late Ground ground;
  late Background background;

  // ── Managers ──
  late ScoreManager scoreManager;
  late DifficultyManager difficultyManager;
  late SpawnManager spawnManager;
  late PowerUpManager powerUpManager;
  final AudioManager audioManager = AudioManager();

  // ── Game state ──
  bool isGameRunning = false;

  /// Speed multiplier applied by power-ups (Rocket Boost = 2.0, Slow Mo = 0.5).
  double speedMultiplier = 1.0;

  /// Current horizontal scroll speed in px/s.
  double get gameSpeed => difficultyManager.currentSpeed * speedMultiplier;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Managers (added as components so they receive update calls)
    scoreManager = ScoreManager();
    difficultyManager = DifficultyManager();
    spawnManager = SpawnManager();
    powerUpManager = PowerUpManager();

    await add(scoreManager);
    await add(difficultyManager);
    await add(spawnManager);
    await add(powerUpManager);

    // World components
    background = Background();
    ground = Ground();
    player = Player();

    await add(background);
    await add(ground);
    await add(player);

    // Start on main menu
    overlays.add('MainMenu');
  }

  // ── Game flow ──

  void startGame() {
    // Reset everything
    scoreManager.reset();
    spawnManager.reset();
    powerUpManager.reset();
    speedMultiplier = 1.0;

    player.reset();
    background.reset();
    ground.reset();

    // Remove any lingering obstacles / power-ups from previous run
    children.whereType<Component>().toList().forEach((c) {
      if (c is Obstacle || c is PowerUp) {
        c.removeFromParent();
      }
    });

    isGameRunning = true;
    audioManager.startBgm();
    overlays.remove('MainMenu');
    overlays.remove('GameOver');
    overlays.remove('Pause');
    overlays.add('Hud');
  }

  void onPlayerHit() {
    if (player.isInvincible) return; // Power-up protection
    if (!isGameRunning) return;

    isGameRunning = false;
    player.die();
    scoreManager.finalise();
    powerUpManager.reset();
    speedMultiplier = 1.0;
    audioManager.playObstacleHit();
    audioManager.stopBgm();
    audioManager.stopSlide();

    if (scoreManager.isNewHighScore) {
      audioManager.playHighScore();
    } else {
      audioManager.playGameOver();
    }

    overlays.remove('Hud');
    overlays.add('GameOver');
  }

  void goToMainMenu() {
    isGameRunning = false;
    powerUpManager.reset();
    speedMultiplier = 1.0;
    audioManager.stopBgm();
    audioManager.stopSlide();

    overlays.remove('Hud');
    overlays.remove('GameOver');
    overlays.remove('Pause');
    overlays.add('MainMenu');
  }

  void pauseGame() {
    isGameRunning = false;
    overlays.remove('Hud');
    overlays.add('Pause');
  }

  void resumeGame() {
    isGameRunning = true;
    overlays.remove('Pause');
    overlays.add('Hud');
  }

  // ── Input ──

  @override
  void onTapDown(TapDownEvent event) {
    if (!isGameRunning) return;
    player.onTapDown();
  }

  @override
  void onTapUp(TapUpEvent event) {
    player.onTapUp();
  }
}
