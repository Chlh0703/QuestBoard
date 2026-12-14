import 'package:flutter/foundation.dart';

import '../theme/quest_board_palette.dart';

class PaletteService {
  static final _palette = ValueNotifier(QuestBoardPalette.brown);

  static QuestBoardPalette get palette => _palette.value;
  static ValueListenable<QuestBoardPalette> get changes => _palette;

  static void initialize(String savedId) =>
      applyPalette(QuestBoardPalette.fromId(savedId));

  static void applyPalette(QuestBoardPalette palette) => _palette.value = palette;
}
