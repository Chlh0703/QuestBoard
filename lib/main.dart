import 'package:quest_board/services/game_service.dart';
import 'package:quest_board/services/windows_log.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:quest_board/controllers/quest_controller.dart';
import 'package:quest_board/repositories/hive_quest_repository.dart';
import 'package:quest_board/services/notification_service.dart';
import 'package:quest_board/services/overlay_quest_service.dart';
import 'package:quest_board/services/player_achievements.dart';
import 'package:quest_board/services/player_service.dart';
import 'package:quest_board/services/quest_notification_scheduler.dart';
import 'package:quest_board/services/storage_service.dart';
import 'package:quest_board/controllers/game_controller.dart';

import 'services/palette_service.dart';
import 'services/reward_service.dart';
import 'services/quest_service.dart';
import 'services/configuration_service.dart';
import 'controllers/overlay_controller.dart';
import 'services/window_service.dart';
import 'services/hotkey_service.dart';
import 'apps/quest_board_app.dart';
import 'apps/overlay_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final windowController = await WindowController.fromCurrentEngine();
  final isOverlay = windowController.arguments.contains("overlay");

  WindowsLog.initialize(overlay: isOverlay);
  if (isOverlay) {
    await runOverlayWindow();
  } else {
    await runMainWindow();
  }
}

Future<void> runMainWindow() async {
  final storageService = StorageService();
  await storageService.initialize();
  // For some test reasons...
  // await storageService.clearDatabase();

  final playerService = PlayerService();
  await playerService.initialize();

  final gameService = GameService();

  final gameController = GameController(
    storageService,
    playerService.statistics,
    gameService,
  );
  await gameController.initialize();
  // Just wanted to play xD
  // gameController.addEnergy(100000);
  final configurationService = ConfigurationService(storageService);
  final configuration = await configurationService.loadConfiguration();

  PaletteService.initialize(configuration.paletteId);

  final playerAchievements = PlayerAchievements(statistics: playerService.statistics,);
  await playerAchievements.initialize();

  final notificationService = NotificationService();
  await notificationService.initialize();

  final rewardService = RewardService(playerService, gameController.addEnergy);
  final notificationScheduler = QuestNotificationScheduler(notificationService);

  final questService = QuestService(
    overlayNotifier: WindowService(),
    questRepository: HiveQuestRepository(storageService),
  );
  await questService.initialize(playerService.statistics.questsCreated > 0);

  final questController = QuestController(
    questService,
    rewardService: rewardService,
    playerService: playerService,
    resetGameProgress: gameController.resetProgress,
    playerAchievements: playerAchievements,
    notificationScheduler: notificationScheduler,
  );
  await questController.initialize(notificationsEnabled: configuration.notificationsEnabled,);

  await WindowService.setupMainWindow();
  await WindowService.initializeMainReceiver(questController);
  await WindowService.prepareOverlay(configuration.alwaysOnTop);

  await HotkeyService.initialize(
    hotkeyModifier: configuration.hotkeyModifier,
    hotkeyMainKey: configuration.hotkeyMainKey,
    showOverlay: () async {
      if (await WindowService.showOverlay(questController)) {
        playerService.statistics.registerOverlayShown();
        await storageService.saveStatistics(playerService.statistics);
      }
    },
  );

  runApp(
    QuestBoardApp(
      questController: questController,
      playerService: playerService,
      playerAchievements: playerAchievements,
      gameController: gameController,
    ),
  );
}

Future<void> runOverlayWindow() async {
  await windowManager.ensureInitialized();
  await windowManager.setAsFrameless();
  await windowManager.setResizable(true);
  await windowManager.setMinimumSize(const Size(255, 223));
  await windowManager.setSize(const Size(400, 350));
  await windowManager.setBackgroundColor(Colors.transparent);

  final overlayController = OverlayController();
  final overlayQuestService = OverlayQuestService([]);
  await WindowService.initializeOverlayReceiver(
    overlayController,
    overlayQuestService,
  );
  final window = await WindowController.fromCurrentEngine();
  await WindowService.sendToMain('overlayReady', window.windowId);
  runApp(
    OverlayApp(
      overlayQuestService: overlayQuestService,
      overlayController: overlayController,
    ),
  );
}
