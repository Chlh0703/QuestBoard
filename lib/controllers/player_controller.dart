import 'package:flutter/foundation.dart';
import 'package:quest_board/models/player_model.dart';

import '../models/achievement_model.dart';
import '../models/player_statistics.dart';
import '../services/statistics_service.dart';
import '../services/achievements_service.dart';
import '../services/player_service.dart';

class PlayerController {
  final PlayerService _playerService;
  final StatisticsService _statisticsService;
  final AchievementsService _achievementsService;

  PlayerController(
    this._playerService,
    this._statisticsService,
    this._achievementsService,
  );

  PlayerModel get player => _playerService.player;
  PlayerStatistics get statistics => _statisticsService.statistics;
  List<AchievementModel> get achievements => _achievementsService.achievements;
  int get unlockedCount => _achievementsService.unlockedCount;
  int get totalAchievements => _achievementsService.totalAchievements;
  double get completionPercentage => _achievementsService.completionPercentage;

  // Listeners
  Listenable get statisticsListenable => _statisticsService;
  Listenable get playerListenable => _playerService;
  Listenable get achievementsListenable => _achievementsService;

  // Actions
  Future<void> registerOverlayShown() async {
    _statisticsService.registerOverlayShown();
    await _statisticsService.saveStatistics();
  }
}
