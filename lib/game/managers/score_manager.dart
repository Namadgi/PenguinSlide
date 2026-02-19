import 'package:flame/components.dart';
import '../penguin_game.dart';

/// Tracks score, distance, and combo multiplier.
class ScoreManager extends Component with HasGameRef<PenguinGame> {
  int _score = 0;
  double _distanceRaw = 0; // Raw distance in pixels for sub-meter tracking
  int _consecutiveClears = 0;
  int _highScore = 0;

  int get score => _score;
  int get distanceMeters => (_distanceRaw / 100).floor(); // ~100px per meter
  double get comboMultiplier {
    if (_consecutiveClears >= 10) return 3.0;
    if (_consecutiveClears >= 5) return 2.0;
    if (_consecutiveClears >= 3) return 1.5;
    return 1.0;
  }

  int get consecutiveClears => _consecutiveClears;
  int get highScore => _highScore;
  bool get isNewHighScore => _score > _highScore && _highScore > 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (!gameRef.isGameRunning) return;

    // Distance-based scoring: +1 per meter
    final prevDistance = distanceMeters;
    _distanceRaw += gameRef.gameSpeed * dt;
    final newDistance = distanceMeters;

    // Add distance points with combo multiplier
    if (newDistance > prevDistance) {
      _score += ((newDistance - prevDistance) * comboMultiplier).floor();
    }
  }

  void onObstacleCleared() {
    _consecutiveClears++;
    // Perfect leap bonus
    _score += (15 * comboMultiplier).floor();
  }

  void onFishCollected() {
    _score += (10 * comboMultiplier).floor();
  }

  void finalise() {
    if (_score > _highScore) {
      _highScore = _score;
    }
  }

  void setHighScore(int value) {
    _highScore = value;
  }

  void reset() {
    _score = 0;
    _distanceRaw = 0;
    _consecutiveClears = 0;
  }
}
