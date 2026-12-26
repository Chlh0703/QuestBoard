import 'package:flutter/foundation.dart';
import 'package:quest_board/models/player_model.dart';

import '../models/achievement_model.dart';
import '../models/player_statistics.dart';
import '../services/player_achievements.dart';
import '../services/player_service.dart';

class PlayerController{
  final PlayerService _playerService;
  final PlayerAchievements _playerAchievements;

  PlayerController(
      this._playerService,
      this._playerAchievements
      );

  PlayerModel get player => _playerService.player;
  PlayerStatistics get statistics => _playerService.statistics;
  List<AchievementModel> get achievements => _playerAchievements.achievements;
  int get unlockedCount => _playerAchievements.unlockedCount;
  int get totalAchievements => _playerAchievements.totalAchievements;
  double get completionPercentage => _playerAchievements.completionPercentage;

  // Listeners
  Listenable get playerListenable => _playerService;
  Listenable get achievementsListenable => _playerAchievements;

  // Actions
  Future<void> registerOverlayShown() async {
    _playerService.statistics.registerOverlayShown();
    await _playerService.saveStatistics();
  }
}