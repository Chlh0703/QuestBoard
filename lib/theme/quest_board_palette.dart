import 'package:material_ui/material_ui.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart' as shad;

enum QuestBoardPalette {
  brown(
    'Brown',
    Brightness.light,
    Color(0xFFBB9066),
    Color(0xFFF2DFB2),
    Color(0xFF352417),
    Color(0xFF254526),
    Color(0xFF783313),
  ),
  paper(
    'Paper',
    Brightness.light,
    Color(0xFFE6DCC6),
    Color(0xFFFFF8E8),
    Color(0xFF372D21),
    Color(0xFF315D38),
    Color(0xFF814400),
  ),
  night(
    'Night',
    Brightness.dark,
    Color(0xFF202329),
    Color(0xFF343942),
    Color(0xFFF4F1EA),
    Color(0xFF9CDCA7),
    Color(0xFFFFC078),
  );

  const QuestBoardPalette(
    this.label,
    this.brightness,
    this.board,
    this.card,
    this.text,
    this.completed,
    this.pause,
  );

  final String label;
  final Brightness brightness;
  final Color board;
  final Color card;
  final Color text;
  final Color completed;
  final Color pause;

  ThemeData get theme => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: board,
      brightness: brightness,
    ),
  );

  shad.ThemeData get shadTheme => brightness == Brightness.dark
      ? const shad.ThemeData(colorScheme: shad.ColorSchemes.darkNeutral)
      : const shad.ThemeData(colorScheme: shad.ColorSchemes.lightNeutral);

  static QuestBoardPalette fromId(String id) =>
      values.firstWhere((palette) => palette.name == id, orElse: () => brown);
}

class BoardAppearance extends InheritedWidget {
  const BoardAppearance({
    super.key,
    required this.palette,
    required super.child,
  });

  final QuestBoardPalette palette;

  static QuestBoardPalette? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BoardAppearance>()?.palette;

  @override
  bool updateShouldNotify(BoardAppearance oldWidget) =>
      oldWidget.palette != palette;
}
