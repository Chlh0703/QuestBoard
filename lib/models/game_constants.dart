abstract final class GameConstants {
  // Board
  static const int boardWidth = 6;
  static const int boardCellCount = boardWidth * boardWidth;

  // Brush
  static const int brushWidth = 3;
  static const int brushCellCount = brushWidth * brushWidth;
  static const int brushCombinations = 1 << brushCellCount;

  // Progression
  static const int seriesCount = 2;
  static const int levelsPerSeries = 15;
  static const int totalLevels = seriesCount * levelsPerSeries;

  // Penalties
  static const int forfeitPenalty = 3;
}