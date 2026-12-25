import 'package:flutter/foundation.dart';

import '../models/game_model.dart';
import '../models/player_statistics.dart';
import '../models/game_constants.dart';
import '../services/game_service.dart';
import '../services/storage_service.dart';

class GameController extends ChangeNotifier {
  final StorageService _storage;
  final PlayerStatistics _statistics;
  final GameService _gameService;

  late GameModel _game;

  late List<int> _target;
  late int _generationClicks;

  bool _initialized = false;

  GameController(this._storage, this._statistics, this._gameService);

  int get levelNumber => _game.levelNumber;
  int get seriesNumber => _gameService.seriesNumber(levelNumber);
  int get levelInSeries => _gameService.levelInSeries(levelNumber);
  int get stateCount => _gameService.stateCount(levelNumber);
  int get forfeitTargetLevel => _gameService.forfeitTargetLevel(levelNumber);
  bool get isLastLevel => _gameService.isLastLevel(levelNumber);
  int get clicksUsed => _game.clicksUsed;
  int get generationClicks => _generationClicks;
  int get energyRemaining => _game.energyRemaining;
  List<int> get brush => List.unmodifiable(_game.brush);
  List<int> get board => List.unmodifiable(_game.board);
  List<int> get target => _target;
  bool get isSolved => _gameService.matches(_game.board, _target);

  Future<void> initialize() async {
    final savedGame = await _storage.loadGame();
    if (savedGame == null) {
      _game = GameModel(brush: _gameService.createRandomBrush());
      await _storage.saveGame(_game);
    } else {
      _game = savedGame;
    }
    if (_statistics.energySpent != _game.energyUsed) {
      _statistics.updateEnergySpent(_game.energyUsed);
      await _storage.saveStatistics(_statistics);
    }
    _generateTarget();
    _initialized = true;
    notifyListeners();
  }

  void _generateTarget() {
    final result = _gameService.targetForCurrentLevel(
      brush: _game.brush,
      levelNumber: levelNumber,
    );

    _target = List.unmodifiable(result.target);
    _generationClicks = result.generationClicks;
  }

  Future<void> tapCell(int row, int column) async {
    _ensureInitialized();
    if (isSolved) return;
    if (energyRemaining <= 0) return;

    _game.board = _gameService.applyBrush(
      _game.board,
      row,
      column,
      _game.brush,
      stateCount,
    );
    _game.useEnergy();
    _game.clicksUsed++;
    _statistics.updateEnergySpent(_game.energyUsed);
    if (isSolved) _statistics.registerLevelSolved();
    notifyListeners();
    await _storage.saveGame(_game);
    await _storage.saveStatistics(_statistics);
  }

  Future<void> addEnergy(int amount) async {
    _ensureInitialized();
    _game.addEnergy(amount);
    notifyListeners();
    await _storage.saveGame(_game);
  }

  Future<void> resetProgress() async {
    _ensureInitialized();
    _game.levelNumber = 1;
    _game.brush = _gameService.createRandomBrush();
    _generateTarget();
    await restartLevel();
  }

  Future<void> restartLevel() async {
    _ensureInitialized();
    _game.clicksUsed = 0;
    _game.board = List<int>.filled(GameConstants.boardCellCount, 0);
    notifyListeners();
    await _storage.saveGame(_game);
  }

  Future<void> forfeitLevel() async {
    _ensureInitialized();
    _game.levelNumber = forfeitTargetLevel;
    _game.clicksUsed = 0;
    _game.board = List<int>.filled(GameConstants.boardCellCount, 0);
    _game.brush = _gameService.createRandomBrush();
    _generateTarget();
    notifyListeners();
    await _storage.saveGame(_game);
  }

  Future<bool> advanceToNextLevel() async {
    _ensureInitialized();
    if (!isSolved || isLastLevel) return false;

    _game.levelNumber++;
    _game.brush = _gameService.createRandomBrush();
    _generateTarget();
    _game.clicksUsed = 0;
    _game.board = List<int>.filled(GameConstants.boardCellCount, 0);
    notifyListeners();
    await _storage.saveGame(_game);
    return true;
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('GameService.initialize() must be called first.');
    }
  }
}
