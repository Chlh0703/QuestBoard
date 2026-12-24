import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:quest_board/models/player_statistics.dart';

import '../models/player_model.dart';
import 'storage_service.dart';

class PlayerService extends ChangeNotifier {
  final StorageService _storage = StorageService();

  PlayerModel? _player;
  PlayerStatistics? _playerStatistics;

  PlayerModel get player => _player!;

  PlayerStatistics get statistics => _playerStatistics!;

  Future<void> initialize() async {
    _player = await _storage.loadPlayer();
    _playerStatistics = await _storage.loadStatistics();

    if (_playerStatistics == null) {
      _playerStatistics = PlayerStatistics();
      await _storage.saveStatistics(_playerStatistics!);
    }

    notifyListeners();
  }

  Future<void> saveStatistics() async {
    await _storage.saveStatistics(statistics);
  }

  Future<void> saveAndSync() async {
    await _storage.savePlayer(player);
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
    notifyListeners();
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
    notifyListeners();
    return defeated;
  }

}