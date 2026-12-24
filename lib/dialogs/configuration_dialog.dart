import '../controllers/quest_controller.dart';
import '../widgets/quest_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;
import '../services/palette_service.dart';
import '../theme/quest_board_palette.dart';
import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:quest_board/services/hotkey_service.dart';

import '../controllers/overlay_controller.dart';
import '../services/configuration_service.dart';

void showConfigurationDialog(BuildContext context, {required QuestController questController,}) {
  HotKeyModifier savedModifier = HotkeyService.modifierKey;
  PhysicalKeyboardKey savedKey = HotkeyService.mainKey;
  bool savedAlwaysOnTop = OverlayController.alwaysOnTop;
  bool savedNotifications = questController.notificationsEnabled;
  QuestBoardPalette savedPalette = PaletteService.palette;
  HotKeyModifier selectedModifier = savedModifier;
  PhysicalKeyboardKey selectedKey = savedKey;
  bool isAlwaysOnTop = savedAlwaysOnTop;
  bool notificationsEnabled = savedNotifications;
  QuestBoardPalette selectedPalette = savedPalette;

  final List<HotKeyModifier> modifiers = HotKeyModifier.values;
  final List<PhysicalKeyboardKey> keys = HotkeyService.supportedKeys;
  final ConfigurationService configurationService = ConfigurationService();

  int tabIndex = 0;
  bool saving = false;
  final messenger = ScaffoldMessenger.of(context);

  Widget buildSelect<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label),
        const SizedBox(height: 4),
        shad.Select<T>(
          value: value,
          itemBuilder: (context, item) => Text(itemLabel(item)),
          popupConstraints: const BoxConstraints(maxHeight: 300, maxWidth: 200),
          onChanged: saving ? null : (item) {
            if (item != null) onChanged(item);
          },
          popup: (_) => shad.SelectPopup(
            items: shad.SelectItemList(
              children: [
                for (final item in items)
                  shad.SelectItemButton(value: item, child: Text(itemLabel(item))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPalettePreview() {
    return BoardAppearance(
      palette: selectedPalette,
      child: Theme(
        data: selectedPalette.theme,
        child: Container(
          color: selectedPalette.board,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: ExcludeFocus(
            child: IgnorePointer(
              child: shad.Theme(data: selectedPalette.shadTheme, child: QuestCard.preview()),
            ),
          ),
        ),
      ),
    );
  }

  showDialog(
    context: context,
    builder: (dialogContext) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: StatefulBuilder(
          builder: (context, setState) {
            Future<void> saveConfiguration() async {
              if (saving) return;
              setState(() => saving = true);
              final modifier = selectedModifier;
              final key = selectedKey;
              final onTop = isAlwaysOnTop;
              final notifications = notificationsEnabled;
              final palette = selectedPalette;
              try {
                if (modifier != savedModifier || key != savedKey) {
                  await configurationService.updateHotkey(modifier: modifier, key: key);
                  savedModifier = modifier;
                  savedKey = key;
                }
                if (onTop != savedAlwaysOnTop) {
                  await configurationService.setOverlayAlwaysOnTop(onTop);
                  savedAlwaysOnTop = onTop;
                }
                if (notifications != savedNotifications) {
                  await questController.setNotificationsEnabled(notifications);
                  await configurationService.setNotificationsEnabled(notifications);
                  savedNotifications = notifications;
                }

                if (palette != savedPalette) {
                  await configurationService.setPalette(palette);
                  savedPalette = palette;
                }
                if (!dialogContext.mounted) return;

                Navigator.of(dialogContext).pop();

                messenger.showSnackBar(
                  const SnackBar(content: Text('Configuration updated successfully')),
                );
              } catch (error) {
                if (!dialogContext.mounted) return;
                setState(() => saving = false);

                messenger.showSnackBar(
                  SnackBar(
                    content: Text(error.toString()),
                  ),
                );
              }
            }

            return shad.AlertDialog(
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Configuration', style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 8),
                  shad.TabList(
                    index: tabIndex,
                    onChanged: (value) => setState(() => tabIndex = value),
                    children: [
                      for (final label in const ['Main', 'Overlay'])
                        shad.TabChildWidget(
                          indexed: true,
                          child: Expanded(
                            child: shad.TabItem(child: Center(heightFactor: 1, child: Text(label))),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              content: SizedBox(
                height: 330,
                child: Material(
                  type: MaterialType.transparency,
                  child: IndexedStack(
                    index: tabIndex,
                    children: [
                      ListView(
                        children: [
                          buildSelect<QuestBoardPalette>(
                            label: 'Board palette',
                            value: selectedPalette,
                            items: QuestBoardPalette.values,
                            itemLabel: (palette) => palette.label,
                            onChanged: (value) => setState(() => selectedPalette = value),
                          ),
                          const SizedBox(height: 16),
                          buildPalettePreview(),
                        ],
                      ),
                      SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Overlay shortcut',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Choose the keyboard combination used to show QuestBoard.',
                            ),

                            const SizedBox(height: 20),

                            Row(
                              children: [
                                Expanded(
                                  child: buildSelect<HotKeyModifier>(
                                    label: 'Modifier key',
                                    value: selectedModifier,
                                    items: modifiers,
                                    itemLabel: (modifier) => modifier.name[0].toUpperCase() + modifier.name.substring(1),
                                    onChanged: (value) => setState(() => selectedModifier = value),
                                  ),
                                ),

                                const SizedBox(width: 16),

                                Transform.translate(
                                  offset: const Offset(0, 10),
                                  child: const Icon(shad.LucideIcons.plus, size: 16, ),
                                ),



                                const SizedBox(width: 16),

                                Expanded(
                                  child: buildSelect<PhysicalKeyboardKey>(
                                    label: 'Main key',
                                    value: selectedKey,
                                    items: keys,
                                    itemLabel: (key) => key.keyLabel.isNotEmpty ? key.keyLabel.toUpperCase() : key.debugName ?? key.toString(),
                                    onChanged: (value) => setState(() => selectedKey = value),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Current selection: '
                              '${selectedModifier.name[0].toUpperCase()}'
                              '${selectedModifier.name.substring(1)} + '
                              '${selectedKey.keyLabel.isNotEmpty
                              ? selectedKey.keyLabel.toUpperCase()
                              : selectedKey.debugName ?? selectedKey.toString()}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),

                            const SizedBox(height: 12),

                            shad.Divider(),

                            const SizedBox(height: 12),

                            shad.Basic(
                              title: const Text('Always on top'),
                              subtitle: const Text('Keep the overlay above other windows.'),
                              trailing: Transform.translate(
                                offset: const Offset(0, 12),
                                child: shad.Switch(
                                  value: isAlwaysOnTop,
                                  onChanged: (value) => setState(() => isAlwaysOnTop = value),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            shad.Basic(
                              theme: const shad.BasicTheme(
                                padding: EdgeInsets.symmetric(vertical: 8),
                              ),
                              title: const Text('Enable notifications'),
                              subtitle: const Text('Receive reminders for quests and tasks.'),
                              trailing: Transform.translate(
                                offset: const Offset(0, 12),
                                child: shad.Switch(
                                  value: isAlwaysOnTop,
                                  onChanged: (value) => setState(() => notificationsEnabled = value),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              actions: [
                shad.TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),

                shad.PrimaryButton(
                  onPressed: saving ? null : saveConfiguration,
                  child: const Text('Save'),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
