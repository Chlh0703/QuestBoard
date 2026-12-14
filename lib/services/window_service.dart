import 'package:flutter/services.dart';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:quest_board/controllers/quest_controller.dart';
import 'package:quest_board/services/quest_overlay_notifier.dart';
import 'package:window_manager/window_manager.dart';
import '../models/quest_model.dart';
import '../controllers/overlay_controller.dart';
import 'overlay_quest_service.dart';
import 'palette_service.dart';

class MainWindowListener extends WindowListener{
  @override
  void onWindowClose() async {
    await windowManager.hide();
  }
}

class WindowService implements QuestOverlayNotifier {
  static const Size _mainWindowMinimumSize = Size(1100, 525);

  static WindowController? _overlayWindow;

  static final MainWindowListener _mainWindowListener = MainWindowListener();

  @override
  Future<void> questsChanged(List<QuestModel> quests) async {
    final data = quests.map((quest) => quest.toMap()).toList();
    await _overlayWindow?.invokeMethod(
      'questsChanged',
      data,
    );
  }

  static Future<void> setupMainWindow() async {
    await windowManager.ensureInitialized();
    await windowManager.setMinimumSize(_mainWindowMinimumSize);

    const windowOptions = WindowOptions(
      size: Size(1200, 800),
      center: true,
      title: "QuestBoard",
    );

    // Prevent the native close button from destroying the window.
    await windowManager.setPreventClose(true);
    // Listen for the native window close event.
    windowManager.addListener(_mainWindowListener);


    await windowManager.waitUntilReadyToShow(
      windowOptions,
          () async {
        await windowManager.show();
        await windowManager.focus();
      },
    );
  }

  static Future<void> createOverlayWindow() async {
    _overlayWindow = await WindowController.create(const WindowConfiguration(arguments: '{"window":"overlay"}', hiddenAtLaunch: false,),);
  }

  static Future<bool> showOverlay() async {
    return await _overlayWindow?.invokeMethod<bool>("showOverlay", PaletteService.palette.name) ?? false;
  }

  static Future<void> syncOverlayPalette() async {
    await _overlayWindow?.invokeMethod('paletteChanged', PaletteService.palette.name);
  }

  static Future<void> hideOverlay() async {
    await _overlayWindow?.invokeMethod("hideOverlay");
  }

  static Future<void> initializeMainReceiver(QuestController questController) async {
    final controller = await WindowController.fromCurrentEngine();
    await controller.setWindowMethodHandler(
          (MethodCall call) async {
        switch (call.method) {
          case 'overlayReady':
            await questController.syncOverlay();
            break;
          case "showMainWindow":
            await windowManager.show();
            await windowManager.focus();
            break;
          case "toggleTask":
            await questController.completeTask(call.arguments["questId"], call.arguments["taskId"], fromOverlay: true, decrease: call.arguments["decrease"] == true);
            break;
          default:
            return null;
        }
        return null;
      },
    );
  }

  static Future<void> initializeOverlayReceiver(OverlayController overlayController, OverlayQuestService overlayQuestService,) async {
    final controller = await WindowController.fromCurrentEngine();
    await controller.setWindowMethodHandler(
          (MethodCall call) async {
        switch (call.method) {
          case 'paletteChanged':
            PaletteService.initialize(call.arguments as String);
            break;
          case "showOverlay":
            PaletteService.initialize(call.arguments as String);
            if (overlayController.visible) return false;
            await overlayController.show();
            return true;
          case "hideOverlay":
            overlayController.hide();
            break;
          case "questsChanged":
            final data = call.arguments as List;
            final quests = data
                .cast<Map>()
                .map((e) => QuestModel.fromMap(
              Map<String, dynamic>.from(e),
            ))
                .toList();
            overlayQuestService.replaceAll(quests);
            break;
          default:
            return null;
        }
        return null;
      },
    );
  }

  static Future<void> sendToMain(
      String method,
      dynamic arguments,
      ) async {
    final windows = await WindowController.getAll();

    for (final window in windows) {
      if (!window.arguments.contains("overlay")) {
        await window.invokeMethod(
          method,
          arguments,
        );
        break;
      }
    }
  }
}