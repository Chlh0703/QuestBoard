import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter_material/shadcn_flutter_material.dart' show MaterialShadcnApp;
import 'package:quest_board/controllers/quest_controller.dart';
import 'package:quest_board/services/player_service.dart';
import 'package:quest_board/controllers/game_controller.dart';

import '../services/palette_service.dart';
import '../theme/quest_board_palette.dart';
import '../screens/home_screen.dart';
import '../services/player_achievements.dart';

class QuestBoardApp extends StatefulWidget {
  final QuestController questController;
  final PlayerService playerService;
  final PlayerAchievements playerAchievements;
  final GameController gameController;

  const QuestBoardApp({
    super.key,
    required this.questController,
    required this.playerService,
    required this.playerAchievements,
    required this.gameController,
  });

  @override
  State<QuestBoardApp> createState() => _QuestBoardAppState();
}

class _QuestBoardAppState extends State<QuestBoardApp> {
  @override
  void dispose() {
    widget.questController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<QuestBoardPalette>(
      valueListenable: PaletteService.changes,
      builder: (context, palette, child) {
        return BoardAppearance(
          palette: palette,
          child: MaterialShadcnApp(
            theme: palette.shadTheme,
            materialTheme: palette.theme,
            debugShowCheckedModeBanner: false,
            home: HomeScreen(
              questController: widget.questController,
              playerService: widget.playerService,
              playerAchievements: widget.playerAchievements,
              gameController: widget.gameController,
            ),
          ),
        );
      },
    );
  }
}
