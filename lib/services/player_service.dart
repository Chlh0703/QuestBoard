import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:quest_board/models/player_statistics.dart';

import '../models/player_model.dart';
import '../repositories/player_repository.dart';

class PlayerService extends ChangeNotifier {
  final PlayerRepository _playerRepository;

  PlayerService({required this._playerRepository});

  PlayerModel? _player;
  PlayerStatistics? _playerStatistics;

  PlayerModel get player => _player!;

  PlayerStatistics get statistics => _playerStatistics!;

  Future<void> initialize() async {
    _player = await _playerRepository.loadPlayer();
    _playerStatistics = await _playerRepository.loadStatistics();

    if (_playerStatistics == null) {
      _playerStatistics = PlayerStatistics();
      await _playerRepository.saveStatistics(_playerStatistics!);
    }

    notifyListeners();
  }

  Future<void> saveStatistics() async {
    await _playerRepository.saveStatistics(statistics);
    notifyListeners();
  }

  Future<void> saveAndSync() async {
    await _playerRepository.savePlayer(player);
    await saveStatistics();
  }

  Future<void> addExperience(int amount) async {
    final previousHealth = player.currentHealth;
    final previousExperience = player.totalExperience;
    player.addExperience(amount);
    final gained = player.totalExperience - previousExperience;
    statistics.registerExperienceChange(gained);
    statistics.registerHealthRecovered(player.currentHealth - previousHealth);
    await saveAndSync();
  }

  Future<bool> takeDamage(int amount) async {
    final previousHealth = player.currentHealth;
    final previousExperience = player.totalExperience;
    final defeated = player.addHp(-amount);
    if (defeated) {
      statistics.registerHealthLost(previousHealth);
      statistics.registerHealthRecovered(player.currentHealth);
      statistics.registerExperienceChange(-previousExperience);
    } else if (player.currentHealth < previousHealth) {
      statistics.registerHealthLost(previousHealth - player.currentHealth);
    } else {
      statistics.registerHealthRecovered(player.currentHealth - previousHealth);
    }
    await saveAndSync();
    return defeated;
  }

}