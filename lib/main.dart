import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/penguin_game.dart';
import 'ui/overlays/game_overlays.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation to match design asset layout (440×956)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Hide system UI for immersive gameplay
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final game = PenguinGame();

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Penguin Slide',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A1628),
      ),
      home: Scaffold(
        body: GameWidget<PenguinGame>(
          game: game,
          overlayBuilderMap: {
            'MainMenu': (context, game) => MainMenu(game: game),
            'Hud': (context, game) => HudOverlay(game: game),
            'GameOver': (context, game) => GameOverOverlay(game: game),
            'Pause': (context, game) => PauseMenu(game: game),
          },
        ),
      ),
    ),
  );
}
