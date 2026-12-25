import 'package:hive/hive.dart';

import 'game_constants.dart';

part 'game_model.g.dart';

@HiveType(typeId: 6)
class GameModel extends HiveObject {
  @HiveField(0)
  List<int> board;

  @HiveField(1)
  int levelNumber;

  @HiveField(2)
  List<int> brush;

  @HiveField(3)
  int energyUsed;

  @HiveField(4)
  int energyRemaining;

  @HiveField(5, defaultValue: 0)
  int clicksUsed;

  GameModel({
    List<int>? board,
    this.levelNumber = 1,
    List<int>? brush,
    this.clicksUsed = 0,
    this.energyUsed = 0,
    this.energyRemaining = 0,
  }) : board = List<int>.of(board ?? List<int>.filled(GameConstants.boardCellCount, 0)),
       brush = List<int>.of(brush ?? _centerBrush());

  static List<int> _centerBrush() {
    final brush = List<int>.filled(GameConstants.brushCellCount, 0);
    brush[brush.length ~/ 2] = 1;
    return brush;
  }

  void useEnergy() {
    energyUsed++;
    energyRemaining--;
  }

  void addEnergy(int amount) {
    energyRemaining += amount;
  }
}
