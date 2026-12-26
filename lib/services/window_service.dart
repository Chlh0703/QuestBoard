import 'package:flutter/services.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:window_manager/window_manager.dart';

import '../controllers/quest_controller.dart';
import '../services/quest_overlay_notifier.dart';
import '../services/palette_service.dart';
import '../models/quest_model.dart';

class MainWindowListener extends WindowListener{
  @override
  void onWindowClose() async {
    await windowManager.hide();
  }
}

class WindowService implements QuestOverlayNotifier {
  static const Size _mainWindowMinimumSize = Size(1100, 525);
  static const MethodChannel _mainChannel = MethodChannel('questboard/main');

  static bool _overlayAlwaysOnTop = true;

  static WindowController? _overlayWindow;
  static final MainWindowListener _mainWindowListener = MainWindowListener();

  static bool get overlayAlwaysOnTop => _overlayAlwaysOnTop;

  @override
  Future<void> questsChanged(List<QuestModel> quests) async {
    if (_overlayWindow == null) return;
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

    await windowManager.setPreventClose(true);
    windowManager.addListener(_mainWindowListener);

    await windowManager.waitUntilReadyToShow(
      windowOptions,
          () async {
        await windowManager.show();
        await windowManager.focus();
      },
    );
  }

  static Future<void> setupOverlay(bool alwaysOnTop) async {
    await WindowController.create(WindowConfiguration(arguments: '{"window":"overlay"}', hiddenAtLaunch: true),);
    await setOverlayAlwaysOnTop(alwaysOnTop);
  }

  static Future<bool> showOverlay() async {
    if (_overlayWindow == null) return false;
    return await _overlayWindow?.invokeMethod<bool>("showOverlay", PaletteService.palette.name) ?? false;
  }

  static Future<void> setOverlayAlwaysOnTop(bool value) async {
    await _mainChannel.invokeMethod('setAlwaysOnTop', value);
    _overlayAlwaysOnTop = value;
  }

  static Future<void> syncOverlayPalette() async {
    await _overlayWindow?.invokeMethod(
      'paletteChanged',
      PaletteService.palette.name,
    );
  }

  static Future<void> initializeMainReceiver(QuestController questController) async {
    final controller = await WindowController.fromCurrentEngine();
    await controller.setWindowMethodHandler(
          (MethodCall call) async {
        switch (call.method) {
          case "overlayReady":
            _overlayWindow = WindowController.fromWindowId(call.arguments as String);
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
}