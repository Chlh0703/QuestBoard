import 'package:flutter/foundation.dart';

import '../models/game_model.dart';
import '../services/game_service.dart';
import '../services/statistics_service.dart';
import '../repositories/game_repository.dart';

class GameController extends ChangeNotifier {
  final GameRepository _gameRepository;
  final StatisticsService _statisticsService;
  final GameService _gameService;

  late GameModel _game;
  late List<int> _target;
  late int _generationClicks;

  bool _initialized = false;

  GameController(this._gameRepository, this._statisticsService, this._gameService);

  int get levelNumber => _game.levelNumber;
  int get seriesNumber => _gameService.seriesNumber(levelNumber);
  int get levelInSeries => _gameService.levelInSeries(levelNumber);
  int get stateCount => _gameService.stateCount(levelNumber);
  int get forfeitTargetLevel => _gameService.forfeitTargetLevel(levelNumber);
  bool get isLastLevel => _gameService.isLastLevel(levelNumber);
  int get clicksUsed => _game.clicksUsed;
  int get generationClicks => _generationClicks;
  int get energyRemaining => _game.energyRemaining;
  List<int> get brush => _game.brush;
  List<int> get board => _game.board;
  List<int> get target => _target;
  bool get isSolved => _gameService.matches(_game.board, _target);

  Future<void> initialize() async {
    final savedGame = await _gameRepository.loadGame();
    if (savedGame == null) {
      _game = GameModel(brush: _gameService.createRandomBrush());
      await _gameRepository.saveGame(_game);
    } else {
      _game = savedGame;
    }
    if (_statisticsService.energySpent != _game.energyUsed) {
      _statisticsService.updateEnergySpent(_game.energyUsed);
      await _statisticsService.saveStatistics();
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

    final newBoard = _gameService.applyBrush(
      _game.board,
      row,
      column,
      _game.brush,
      stateCount,
    );
    _game.applyMove(newBoard);
    _statisticsService.updateEnergySpent(_game.energyUsed);
    if (isSolved) _statisticsService.registerLevelSolved();
    notifyListeners();
    await _gameRepository.saveGame(_game);
    await _statisticsService.saveStatistics();
  }

  Future<void> addEnergy(int amount) async {
    _ensureInitialized();
    _game.addEnergy(amount);
    notifyListeners();
    await _gameRepository.saveGame(_game);
  }

  Future<void> restartLevel() async {
    _ensureInitialized();
    _game.resetBoard();
    notifyListeners();
    await _gameRepository.saveGame(_game);
  }

  Future<void> _startLevel(int newLevel) async {
    _game.startLevel(newLevel, _gameService.createRandomBrush(),);

    _generateTarget();
    notifyListeners();
    await _gameRepository.saveGame(_game);
  }

  Future<void> resetProgress() async {
    _ensureInitialized();
    await _startLevel(1);
  }

  Future<void> forfeitLevel() async {
    _ensureInitialized();
    await _startLevel(forfeitTargetLevel);
  }

  Future<bool> advanceToNextLevel() async {
    _ensureInitialized();
    if (!isSolved || isLastLevel) return false;

    await _startLevel(levelNumber + 1);
    return true;
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('GameController.initialize() must be called first.');
    }
  }
}
