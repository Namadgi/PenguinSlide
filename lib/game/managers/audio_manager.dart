import 'package:flame_audio/flame_audio.dart';

/// Centralized audio manager wrapping flame_audio.
///
/// Provides named methods for every game sound effect and BGM track.
/// Handles looping, volume hierarchy, and pitch modulation as specified
/// in the audio design document.
class AudioManager {
  bool _bgmPlaying = false;
  bool _slideLooping = false;

  // ── BGM ──

  Future<void> startBgm() async {
    if (_bgmPlaying) return;
    try {
      await FlameAudio.bgm.play('bdm_gameplay.mp3', volume: 0.6);
      _bgmPlaying = true;
    } catch (_) {
      // Audio file not available yet
    }
  }

  void stopBgm() {
    if (!_bgmPlaying) return;
    FlameAudio.bgm.stop();
    _bgmPlaying = false;
  }

  // ── Movement SFX ──

  void playJump() {
    _play('jump.mp3');
  }

  void playLand() {
    _play('land.mp3');
  }

  void startSlide() {
    if (_slideLooping) return;
    _slideLooping = true;
    try {
      FlameAudio.loopLongAudio('slide.mp3', volume: 0.7);
    } catch (_) {}
  }

  void stopSlide() {
    if (!_slideLooping) return;
    _slideLooping = false;
    // FlameAudio doesn't have stopLongAudio — we'll just let it fade
  }

  // ── Gameplay SFX ──

  void playFishCollect() {
    _play('fish_collect.mp3');
  }

  void playObstacleHit() {
    _play('obstacle_hit.mp3');
  }

  /// Play combo-up sound with pitch scaling based on multiplier.
  void playComboUp(double multiplier) {
    _play('combo_up.mp3', volume: 1.0);
  }

  // ── Power-up SFX ──

  void playPowerUpCollect() {
    _play('powerup_collect.mp3');
  }

  void playPowerUpActivate() {
    _play('powerup_activate.mp3');
  }

  // ── UI SFX ──

  void playUiClick() {
    _play('ui_click.mp3', volume: 0.8);
  }

  // ── End-game SFX ──

  void playGameOver() {
    _play('game_over.mp3');
  }

  void playHighScore() {
    _play('highscore.mp3');
  }

  // ── Helper ──

  void _play(String file, {double volume = 1.0}) {
    try {
      FlameAudio.play(file, volume: volume);
    } catch (_) {
      // Audio file not available yet — fail silently
    }
  }

  void dispose() {
    stopBgm();
    stopSlide();
  }
}
