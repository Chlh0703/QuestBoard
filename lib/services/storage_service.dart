import 'package:hive_flutter/hive_flutter.dart';
import 'package:quest_board/models/player_statistics.dart';
import 'package:quest_board/models/configuration_model.dart';
import 'package:quest_board/models/game_model.dart';

import '../models/quest_model.dart';
import '../models/player_model.dart';
import '../models/task_model.dart';

class StorageService {
  static const String questBoxName = "quests";
  static const String archivedQuestBoxName = "archived_quests";
  static const String playerBoxName = 'player';
  static const String statisticsBoxName = 'statistics';
  static const String achievementBoxName = 'achievement_states';
  static const String configurationBoxName = 'configuration';
  static const String gameBoxName = 'game';

  Box<QuestModel> get _questBox => Hive.box<QuestModel>(questBoxName);
  Box<QuestModel> get _archivedQuestBox => Hive.box<QuestModel>(archivedQuestBoxName);
  Box<PlayerModel> get _playerBox => Hive.box<PlayerModel>(playerBoxName);
  Box<PlayerStatistics> get _statisticsBox => Hive.box<PlayerStatistics>(statisticsBoxName);
  Box<ConfigurationModel> get _configurationBox => Hive.box<ConfigurationModel>(configurationBoxName);
  Box<GameModel> get _gameBox => Hive.box<GameModel>(gameBoxName);
  Box get _achievementBox => Hive.box(achievementBoxName);

  Future<void> initialize() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(QuestModelAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(PlayerModelAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(TaskModelAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(PlayerStatisticsAdapter());
    if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(ConfigurationModelAdapter());
    if (!Hive.isAdapterRegistered(6)) Hive.registerAdapter(GameModelAdapter());

    await Hive.openBox<QuestModel>(questBoxName);
    await Hive.openBox<PlayerModel>(playerBoxName);
    await Hive.openBox<QuestModel>(archivedQuestBoxName);
    await Hive.openBox<PlayerStatistics>(statisticsBoxName);
    await _migrateDailyQuestCounts();
    await Hive.openBox(achievementBoxName);
    await Hive.openBox<ConfigurationModel>(configurationBoxName);
    await Hive.openBox<GameModel>(gameBoxName);
  }

  Future<void> _migrateDailyQuestCounts() async {
    const oldBoxName = 'daily_quests_created';
    if (!await Hive.boxExists(oldBoxName)) return;

    final daily = await Hive.openBox<Map>(oldBoxName);
    final totals = [0, 0, 0];
    for (final counts in daily.values) {
      for (var index = 0; index < totals.length; index++) {
        totals[index] += (counts[index + 1] as int?) ?? 0;
      }
    }
    final statistics = await loadStatistics() ?? PlayerStatistics(
      questsCreated: totals.reduce((a, b) => a + b),
    );
    statistics.createdQuestsByType = totals;
    await saveStatistics(statistics);
    await daily.deleteFromDisk();
  }

  Future<List<QuestModel>> loadQuests() async {
    return _questBox.values.toList();
  }

  Future<void> saveQuests(List<QuestModel> quests) async {
    await _questBox.clear();
    await _questBox.addAll(quests);
  }

  Future<List<QuestModel>> loadArchivedQuests() async {
    return _archivedQuestBox.values.toList();
  }

  Future<void> saveArchivedQuests(List<QuestModel> quests,) async {
    await _archivedQuestBox.clear();
    await _archivedQuestBox.addAll(quests);
  }

  Future<PlayerModel> loadPlayer() async {
    final player = _playerBox.get('player');

    if (player != null) {
      return player;
    }

    final newPlayer = PlayerModel();
    await _playerBox.put('player', newPlayer);

    return newPlayer;
  }

  Future<void> savePlayer(PlayerModel player) async {
    await _playerBox.put('player', player);
  }

  Future<PlayerStatistics?> loadStatistics() async {
    return _statisticsBox.get('player_statistics');
  }

  Future<void> saveStatistics(PlayerStatistics statistics) async {
    await _statisticsBox.put('player_statistics', statistics);
  }

  Map<dynamic, dynamic>? loadAchievementState(String id) {
    final box = Hive.box(achievementBoxName);

    final data = box.get(id);

    if (data is Map) {
      return data;
    }

    return null;
  }

  // Guarda el estado de un achievement.
  Future<void> saveAchievementState(
      String id, {
        required bool unlocked,
        DateTime? unlockedAt,
      }) async {

    await _achievementBox.put(id, {
      'unlocked': unlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
    });
  }

  ConfigurationModel loadConfiguration() {
    return _configurationBox.get('settings') ?? ConfigurationModel();
  }

  Future<void> saveConfiguration(ConfigurationModel configuration) =>
      _configurationBox.put('settings', configuration);

  Future<GameModel?> loadGame() async {
    return _gameBox.get('game');
  }

  Future<void> saveGame(GameModel game) async {
    await _gameBox.clear();
    await _gameBox.put('game', game);
  }

  Future<void> clearDatabase() async {
    await _questBox.clear();
    await _archivedQuestBox.clear();
    await _playerBox.clear();
    await _statisticsBox.clear();
    await _achievementBox.clear();
    await _configurationBox.clear();
    await _gameBox.clear();
  }
}
