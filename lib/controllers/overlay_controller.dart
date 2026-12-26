import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';
import 'package:material_ui/material_ui.dart';

import '../models/quest_model.dart';
import '../models/task_model.dart';
import '../services/palette_service.dart';

class OverlayController extends ChangeNotifier { // Controllador de overlay
  List<QuestModel> _quests = const [];

  static const MethodChannel _overlayChannel = MethodChannel('questboard/overlay'); // Variable del method Channel

  bool _visible = false;

  List<QuestModel> get quests => _quests;
  bool get visible => _visible;

  Future<void> initialize() async {
    await windowManager.ensureInitialized();
    await windowManager.setAsFrameless();
    await windowManager.setResizable(true);
    await windowManager.setMinimumSize(const Size(255, 223));
    await windowManager.setSize(const Size(400, 350));
    await windowManager.setBackgroundColor(Colors.transparent);

    final window = await WindowController.fromCurrentEngine();

    await _initializeReceiver(window);
    await _sendToMain('overlayReady', window.windowId);
  }

  Future<void> show() async {
    if (visible) return;
    _visible = true;
    await _overlayChannel.invokeMethod('disableClickThrough');
    notifyListeners();
  }

  Future<void> hide() async {
    if (!visible) return;
    _visible = false;
    await _overlayChannel.invokeMethod('enableClickThrough');
    notifyListeners();
  }

  void updateQuests(List<QuestModel> quests) {
    _quests = List.unmodifiable(quests);
    notifyListeners();
  }

  List<QuestModel> questsByClassification(int classification) {
    return _quests
        .where((quest) => quest.classification == classification)
        .toList();
  }

  Future<void> toggleTask(QuestModel quest, TaskModel task, bool decrease) async {
    await _sendToMain(
      "toggleTask",
      {
        "questId": quest.id,
        "taskId": task.id,
        "decrease": decrease,
      },
    );
  }

  Future<void> showMainWindow() async {
    await _sendToMain("showMainWindow", null);
  }

  static Future<void> _sendToMain(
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

  static Future<void> sendToOverlay(
      String method,
      dynamic arguments,
      ) async {
    final windows = await WindowController.getAll();

    for (final window in windows) {
      if (window.arguments.contains("overlay")) {
        await window.invokeMethod(
          method,
          arguments,
        );
        break;
      }
    }
  }

  Future<void> _initializeReceiver(WindowController controller) async {
    await controller.setWindowMethodHandler(
          (MethodCall call) async {
        switch (call.method) {
          case 'paletteChanged':
            PaletteService.initialize(call.arguments as String);
            break;
          case "showOverlay":
            PaletteService.initialize(call.arguments as String);
            if (visible) return false;
            await show();
            return true;
          case "questsChanged":
            final data = call.arguments as List;
            final quests = data
                .cast<Map>()
                .map((e) => QuestModel.fromMap(
              Map<String, dynamic>.from(e),
            ))
                .toList();
            updateQuests(quests);
            break;
          default:
            return null;
        }
        return null;
      },
    );
  }
}