import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:flutter/services.dart';

class HotkeyService extends ChangeNotifier {
  // Static significa que no cal rcear instancia, Future void esque es asincrona y no se espera nada a devolver
  // Guarda una funcion como variable (VoidCallback)
  static HotKeyModifier modifierKey = HotKeyModifier.control;
  static PhysicalKeyboardKey mainKey = PhysicalKeyboardKey.keyS;

  static VoidCallback? _showOverlay;

  static const List<PhysicalKeyboardKey> supportedKeys = [
    PhysicalKeyboardKey.keyA,
    PhysicalKeyboardKey.keyB,
    PhysicalKeyboardKey.keyD,
    PhysicalKeyboardKey.keyE,
    PhysicalKeyboardKey.keyF,
    PhysicalKeyboardKey.keyG,
    PhysicalKeyboardKey.keyH,
    PhysicalKeyboardKey.keyK,
    PhysicalKeyboardKey.keyL,
    PhysicalKeyboardKey.keyM,
    PhysicalKeyboardKey.keyP,
    PhysicalKeyboardKey.keyQ,
    PhysicalKeyboardKey.keyR,
    PhysicalKeyboardKey.keyS,
    PhysicalKeyboardKey.keyT,
    PhysicalKeyboardKey.keyW,
    PhysicalKeyboardKey.keyX,
    PhysicalKeyboardKey.keyY,
    PhysicalKeyboardKey.keyZ,
  ];

  static HotKeyModifier _modifierFromName(String name) =>
      HotKeyModifier.values.firstWhere(
        (modifier) => modifier.name == name,
        orElse: () => HotKeyModifier.control,
      );

  static PhysicalKeyboardKey _keyFromDebugName(String name) =>
      supportedKeys.firstWhere(
        (key) => key.debugName == name,
        orElse: () => PhysicalKeyboardKey.keyS,
      );

  static Future<void> initialize({required String hotkeyModifier, required String hotkeyMainKey, required VoidCallback showOverlay,}) async {
    modifierKey = _modifierFromName(hotkeyModifier);
    mainKey = _keyFromDebugName(hotkeyMainKey);

    _showOverlay = showOverlay;

    await _registerHotkey();
  }

  static Future<void> _registerHotkey() async {
    await hotKeyManager.unregisterAll();
    final hotKey = HotKey(
      key: mainKey,
      modifiers: [modifierKey],
      scope: HotKeyScope.system,
    );
    await hotKeyManager.register(
      hotKey,
      keyDownHandler: (_) {
        _showOverlay?.call();
      },
    );
  }

  static Future<void> updateHotkey({
    required HotKeyModifier modifier,
    required PhysicalKeyboardKey key,
  }) async {
    modifierKey = modifier;
    mainKey = key;
    await _registerHotkey();
  }
}