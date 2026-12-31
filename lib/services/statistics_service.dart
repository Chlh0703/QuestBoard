import 'package:flutter/foundation.dart';

import '../models/player_statistics.dart';
import '../repositories/player_repository.dart';

class StatisticsService extends ChangeNotifier {
  final PlayerRepository _playerRepository;
  late final PlayerStatistics _statistics;

  StatisticsService({required this._playerRepository});

  Future<void> initialize() async {
    final saved = await _playerRepository.loadStatistics();
    _statistics = saved ?? PlayerStatistics();
    if (saved == null) await _playerRepository.saveStatistics(_statistics);
    notifyListeners();
  }

  PlayerStatistics get statistics => _statistics;
  int get totalQuestsCompleted => _statistics.totalQuestsCompleted;
  int get questsCreated => _statistics.questsCreated;
  int get energySpent => _statistics.energySpent;

  // Group changes from the same action into a single write.
  Future<void> saveStatistics() async {
    await _playerRepository.saveStatistics(_statistics);
    notifyListeners();
  }

  void registerQuestCreated(int classification) {
    if (classification < 1 || classification > 3) return;
    _statistics.questsCreated++;
    _statistics.createdQuestsByType[classification - 1]++;
  }

  void registerQuestCompleted(int classification, bool positive) {
    if (classification < 1 || classification > 3) return;

    final index = classification - 1;

    if (positive) {
      _statistics.completedQuestsByType[index]++;
    } else if (_statistics.completedQuestsByType[index] > 0) {
      _statistics.completedQuestsByType[index]--;
    }
  }

  void registerTasksCompleted({int amount = 1, bool fromOverlay = false}) {
    if (amount <= 0) return;
    if (fromOverlay) {
      _statistics.tasksCompletedOverlay += amount;
    } else {
      _statistics.tasksCompletedMain += amount;
    }
  }

  void registerExperienceChange(int amount) {
    if (amount >= 0) {
      _statistics.totalExperienceEarned += amount;
    } else {
      _statistics.experienceLost -= amount;
    }
  }

  void registerHealthLost(int amount) {
    if (amount > 0) _statistics.healthLost += amount;
  }

  void registerHealthRecovered(int amount) {
    if (amount > 0) _statistics.healthRecovered += amount;
  }

  void registerOverlayShown() {
    _statistics.overlayShows++;
  }

  void registerLevelSolved() {
    _statistics.levelsSolved++;
  }

  void updateEnergySpent(int totalEnergyUsed) {
    if (totalEnergyUsed >= 0) _statistics.energySpent = totalEnergyUsed;
  }
}
