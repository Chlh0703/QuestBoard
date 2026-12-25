
import 'dart:math';

import '../models/game_constants.dart';

class GameService {
  final Random _random = Random();

  int seriesNumber(int levelNumber) {return ((levelNumber - 1) ~/ GameConstants.levelsPerSeries) + 1;}
  int levelInSeries(int levelNumber) {return ((levelNumber - 1) % GameConstants.levelsPerSeries) + 1;}
  int stateCount(int levelNumber) {return seriesNumber(levelNumber) == 2 ? 4 : 2;}
  int forfeitTargetLevel(int levelNumber) {return max(1, levelNumber - GameConstants.forfeitPenalty);}
  bool isLastLevel(int levelNumber) {return levelNumber >= GameConstants.totalLevels;}

  List<int> createRandomBrush() {
    final brush = List<int>.filled(GameConstants.brushCellCount, 0);
    brush[brush.length ~/ 2] = 1;

    for (var index = 0; index < brush.length; index++) {
      if (index == brush.length ~/ 2) {
        brush[brush.length ~/ 2] = 1;
      } else if (_random.nextBool()) {
        brush[index] = 1;
      }
    }

    return brush;
  }

  List<int> applyBrush(
      List<int> currentBoard,
      int row,
      int column,
      List<int> brush,
      int numberOfStates,
      ) {
    if (row < 0 || row >= GameConstants.boardWidth || column < 0 || column >= GameConstants.boardWidth) {
      throw RangeError('Tapped cell must be inside the 6×6 board.');
    }

    final nextBoard = List<int>.of(currentBoard);
    const brushWidth = GameConstants.brushWidth;
    for (int brushIndex = 0; brushIndex < brush.length; brushIndex++) {
      if (brush[brushIndex] == 0) continue;

      final brushRow = brushIndex ~/ brushWidth;
      final brushColumn = brushIndex % brushWidth;
      final affectedRow = row + brushRow - brushWidth ~/ 2;
      final affectedColumn = column + brushColumn - brushWidth ~/ 2;

      if (affectedRow < 0 || affectedRow >= GameConstants.boardWidth || affectedColumn < 0 || affectedColumn >= GameConstants.boardWidth) {
        continue;
      }

      final index = affectedRow * GameConstants.boardWidth + affectedColumn;
      nextBoard[index] = (nextBoard[index] + 1) % numberOfStates;
    }
    return nextBoard;
  }

  bool matches(List<int> currentBoard, List<int> targetBoard) {
    for (var index = 0; index < GameConstants.boardCellCount; index++) {
      if (currentBoard[index] != targetBoard[index]) return false;
    }
    return true;
  }

  ({List<int> target, int generationClicks}) targetForCurrentLevel({
    required List<int> brush,
    required int levelNumber,
  }) {
    var brushCode = 0;
    for (final cell in brush) {
      brushCode = (brushCode << 1) | cell;
    }
    // Agafar segons el nivel aixi es consistent
    final random = Random(levelNumber * GameConstants.brushCombinations + brushCode);
    final generationTaps = levelInSeries(levelNumber);
    final generationClicks = generationTaps + random.nextInt((generationTaps * 2) - generationTaps + 1);

    var randomTarget = List<int>.filled(GameConstants.boardCellCount, 0);

    for (var tap = 0; tap < generationClicks; tap++) {
      randomTarget = applyBrush(
        randomTarget,
        random.nextInt(GameConstants.boardWidth),
        random.nextInt(GameConstants.boardWidth),
        brush,
        stateCount(levelNumber),
      );
    }

    return (target: randomTarget, generationClicks: generationClicks);
  }
}