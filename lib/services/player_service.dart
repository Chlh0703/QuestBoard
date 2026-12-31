import 'package:flutter/foundation.dart';

import '../models/player_model.dart';
import '../repositories/player_repository.dart';
import 'statistics_service.dart';

class PlayerService extends ChangeNotifier {
  final PlayerRepository _playerRepository;
  final StatisticsService _statisticsService;

  PlayerService({
    required this._playerRepository,
    required this._statisticsService,
  });

  PlayerModel? _player;
  PlayerModel get player => _player!;

  Future<void> initialize() async {
    _player = await _playerRepository.loadPlayer();
    notifyListeners();
  }

  Future<void> saveAndSync() async {
    await _playerRepository.savePlayer(player);
    await _statisticsService.saveStatistics();
    notifyListeners();
  }

  Future<void> addExperience(int amount) async {
    final previousHealth = player.currentHealth;
    final previousExperience = player.totalExperience;
    player.addExperience(amount);
    final gained = player.totalExperience - previousExperience;
    _statisticsService.registerExperienceChange(gained);
    _statisticsService.registerHealthRecovered(
      player.currentHealth - previousHealth,
    );
    await saveAndSync();
  }

  Future<bool> takeDamage(int amount) async {
    final previousHealth = player.currentHealth;
    final previousExperience = player.totalExperience;
    final defeated = player.addHp(-amount);
    if (defeated) {
      _statisticsService.registerHealthLost(previousHealth);
      _statisticsService.registerHealthRecovered(player.currentHealth);
      _statisticsService.registerExperienceChange(-previousExperience);
    } else if (player.currentHealth < previousHealth) {
      _statisticsService.registerHealthLost(
        previousHealth - player.currentHealth,
      );
    } else {
      _statisticsService.registerHealthRecovered(
        player.currentHealth - previousHealth,
      );
    }
    await saveAndSync();
    return defeated;
  }
}
