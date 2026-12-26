import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter_material/shadcn_flutter_material.dart' show MaterialShadcnApp;
import 'package:quest_board/controllers/quest_controller.dart';
import 'package:quest_board/controllers/game_controller.dart';

import '../controllers/player_controller.dart';
import '../services/palette_service.dart';
import '../theme/quest_board_palette.dart';
import '../screens/home_screen.dart';

class HomeScreenApp extends StatefulWidget {
  final QuestController questController;
  final PlayerController playerController;
  final GameController gameController;

  const HomeScreenApp({
    super.key,
    required this.questController,
    required this.playerController,
    required this.gameController,
  });

  @override
  State<HomeScreenApp> createState() => _HomeScreenAppState();
}

class _HomeScreenAppState extends State<HomeScreenApp> {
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
              playerController: widget.playerController,
              gameController: widget.gameController,
            ),
          ),
        );
      },
    );
  }
}
