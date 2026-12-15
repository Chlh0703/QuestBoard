import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:quest_board/controllers/quest_controller.dart';
import 'package:quest_board/services/quest_overlay_notifier.dart';
import 'package:window_manager/window_manager.dart';
import '../models/quest_model.dart';
import '../controllers/overlay_controller.dart';
import 'overlay_quest_service.dart';
import 'palette_service.dart';
import 'windows_log.dart';

class MainWindowListener extends WindowListener{
  @override
  void onWindowClose() async {
    await windowManager.hide();
  }
}

class _OverlayCloseListener extends WindowListener {
  final OverlayController controller;
  _OverlayCloseListener(this.controller);

  @override
  void onWindowClose() {
    controller.hide();
  }
}

class WindowService implements QuestOverlayNotifier {
  static const Size _mainWindowMinimumSize = Size(1100, 525);

  static WindowController? _overlayWindow;
  static bool _overlayReady = false;
  static final _receiverReady = Completer<void>();
  static bool _firstSyncDone = false;
  static bool _opening = false;

  static final MainWindowListener _mainWindowListener = MainWindowListener();

  @override
  Future<void> questsChanged(List<QuestModel> quests) async {
    if (!_overlayReady) return;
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

    if (!Platform.isWindows) {
      await windowManager.setPreventClose(true);
      windowManager.addListener(_mainWindowListener);
    }

    await windowManager.waitUntilReadyToShow(
      windowOptions,
          () async {
        await windowManager.show();
        await windowManager.focus();
      },
    );
  }

  static Future<void> prepareOverlay(bool alwaysOnTop) async {
    if (!Platform.isWindows) await _createOverlayWindow();
    await setOverlayAlwaysOnTop(alwaysOnTop);
  }

  static Future<void> setOverlayAlwaysOnTop(bool value) async {
    if (Platform.isWindows && !_overlayReady) {
      OverlayController.alwaysOnTop = value;
      return;
    }
    await OverlayController.setAlwaysOnTop(value);
  }

  static Future<void> _createOverlayWindow() async {
    _overlayWindow = await WindowController.create(WindowConfiguration(arguments: '{"window":"overlay"}', hiddenAtLaunch: Platform.isWindows,),);
  }

  static Future<bool> showOverlay(QuestController questController) async {
    if (Platform.isWindows && !_firstSyncDone) {
      if (_opening) return false;
      _opening = true;
      try {
        if (_overlayWindow == null) {
          WindowsLog.write('First shortcut: creating overlay');
          await _createOverlayWindow();
        }
        await _receiverReady.future.timeout(const Duration(seconds: 15));
        await questController.syncOverlay();
        await OverlayController.setAlwaysOnTop(OverlayController.alwaysOnTop);
        _firstSyncDone = true;
        WindowsLog.write('Overlay ready and synced');
      } finally {
        _opening = false;
      }
    }
    if (!_overlayReady) return false;
    return await _overlayWindow?.invokeMethod<bool>("showOverlay", PaletteService.palette.name) ?? false;
  }

  static Future<void> syncOverlayPalette() async {
    if (!_overlayReady) return;
    await _overlayWindow?.invokeMethod('paletteChanged', PaletteService.palette.name);
  }

  static Future<void> hideOverlay() async {
    if (!_overlayReady) return;
    await _overlayWindow?.invokeMethod("hideOverlay");
  }

  static Future<void> initializeMainReceiver(QuestController questController) async {
    final controller = await WindowController.fromCurrentEngine();
    await controller.setWindowMethodHandler(
          (MethodCall call) async {
        switch (call.method) {
          case 'overlayReady':
            _overlayWindow = WindowController.fromWindowId(call.arguments as String);
            _overlayReady = true;
            if (Platform.isWindows) {
              if (!_receiverReady.isCompleted) _receiverReady.complete();
            } else {
              await questController.syncOverlay();
            }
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
    if (Platform.isWindows) {
      // Alt+F4 on the overlay hides it; the shortcut reuses the same engine.
      windowManager.addListener(_OverlayCloseListener(overlayController));
      await windowManager.setPreventClose(true);
    }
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
            await overlayController.hide();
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