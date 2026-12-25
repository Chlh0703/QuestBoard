import 'package:hive/hive.dart';

import 'game_constants.dart';

part 'game_model.g.dart';

@HiveType(typeId: 6)
class GameModel extends HiveObject {
  @HiveField(0)
  List<int> _board;

  @HiveField(1)
  int _levelNumber;

  @HiveField(2)
  List<int> _brush;

  @HiveField(3)
  int _energyUsed;

  @HiveField(4)
  int _energyRemaining;

  @HiveField(5, defaultValue: 0)
  int _clicksUsed;

  GameModel({
    List<int>? board,
    this._levelNumber = 1,
    List<int>? brush,
    this._clicksUsed = 0,
    this._energyUsed = 0,
    this._energyRemaining = 0,
  }) : _board = board == null ? _emptyBoard() : List<int>.unmodifiable(board),
       _brush = List<int>.unmodifiable(brush ?? _centerBrush());

  List<int> get board => _board;
  List<int> get brush => _brush;
  int get levelNumber => _levelNumber;
  int get energyUsed => _energyUsed;
  int get energyRemaining => _energyRemaining;
  int get clicksUsed => _clicksUsed;

  static List<int> _emptyBoard() => List<int>.unmodifiable(List<int>.filled(GameConstants.boardCellCount, 0));

  static List<int> _centerBrush() {
    final brush = List<int>.filled(GameConstants.brushCellCount, 0);
    brush[brush.length ~/ 2] = 1;
    return brush;
  }

  void applyMove(List<int> newBoard) {
    _board = List<int>.unmodifiable(newBoard);
    _energyUsed++;
    _energyRemaining--;
    _clicksUsed++;
  }

  void addEnergy(int amount) {
    _energyRemaining += amount;
  }

  void resetBoard() {
    _clicksUsed = 0;
    _board = _emptyBoard();
  }

  void startLevel(int newLevel, List<int> newBrush) {
    _levelNumber = newLevel;
    _brush = List<int>.unmodifiable(newBrush);
    resetBoard();
  }
}
