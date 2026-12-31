import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quest_board/controllers/player_controller.dart';
import 'package:quest_board/repositories/hive_game_repository.dart';
import 'package:quest_board/repositories/hive_player_repository.dart';

import 'apps/overlay_app.dart';
import 'apps/home_screen_app.dart';
import 'controllers/game_controller.dart';
import 'controllers/overlay_controller.dart';
import 'controllers/quest_controller.dart';
import 'repositories/hive_quest_repository.dart';
import 'services/game_service.dart';
import 'services/notification_service.dart';
import 'services/achievements_service.dart';
import 'services/player_service.dart';
import 'services/statistics_service.dart';
import 'services/quest_notification_scheduler.dart';
import 'services/storage_service.dart';
import 'services/palette_service.dart';
import 'services/reward_service.dart';
import 'services/quest_service.dart';
import 'services/configuration_service.dart';
import 'services/window_service.dart';
import 'services/hotkey_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final windowController = await WindowController.fromCurrentEngine();
  final isOverlay = windowController.arguments.contains("overlay");

  if (isOverlay) {
    await runOverlayWindow();
  } else {
    await runMainWindow();
  }
}

Future<void> runMainWindow() async {
  final storageService = StorageService();
  await storageService.initialize();
  final playerRepository = HivePlayerRepository(storageService);
  // For some test reasons...
  // await storageService.clearDatabase();

  final statisticsService = StatisticsService(playerRepository: playerRepository);
  await statisticsService.initialize();

  final playerService = PlayerService(
    playerRepository: playerRepository,
    statisticsService: statisticsService,
  );
  await playerService.initialize();

  final gameService = GameService();

  final gameController = GameController(
    HiveGameRepository(storageService),
    statisticsService,
    gameService,
  );
  await gameController.initialize();
  // Just wanted to play xD
  // gameController.addEnergy(100000);
  final configurationService = ConfigurationService(storageService);
  final configuration = await configurationService.loadConfiguration();

  PaletteService.initialize(configuration.paletteId);

  final achievementsService = AchievementsService(
    playerRepository: playerRepository,
    statisticsService: statisticsService,
  );
  await achievementsService.initialize();

  final playerController = PlayerController(
    playerService,
    statisticsService,
    achievementsService,
  );

  final notificationService = NotificationService();
  await notificationService.initialize();

  final rewardService = RewardService(playerService, gameController.addEnergy);
  final notificationScheduler = QuestNotificationScheduler(notificationService);

  final questService = QuestService(
    overlayNotifier: WindowService(),
    questRepository: HiveQuestRepository(storageService),
  );
  await questService.initialize(statisticsService.questsCreated > 0);

  final questController = QuestController(
    questService,
    rewardService: rewardService,
    playerService: playerService,
    statisticsService: statisticsService,
    resetGameProgress: gameController.resetProgress,
    achievementsService: achievementsService,
    notificationScheduler: notificationScheduler,
  );
  await questController.initialize(notificationsEnabled: configuration.notificationsEnabled,);

  await WindowService.setupMainWindow();
  await WindowService.initializeMainReceiver(questController);
  await WindowService.setupOverlay(configuration.alwaysOnTop);

  await HotkeyService.initialize(
    hotkeyModifier: configuration.hotkeyModifier,
    hotkeyMainKey: configuration.hotkeyMainKey,
    showOverlay: () async {
      if (await WindowService.showOverlay()) {
        await playerController.registerOverlayShown();
      }
    },
  );

  runApp(
    HomeScreenApp(
      questController: questController,
      playerController: playerController,
      gameController: gameController,
    ),
  );
}

Future<void> runOverlayWindow() async {
  final overlayController = OverlayController();
  await overlayController.initialize();
  runApp(
    OverlayApp(overlayController: overlayController,),
  );
}
