import '../models/player_model.dart';
import '../models/player_statistics.dart';

abstract interface class PlayerRepository {
  Future<PlayerModel> loadPlayer();

  Future<void> savePlayer(PlayerModel player);

  Future<PlayerStatistics?> loadStatistics();

  Future<void> saveStatistics(PlayerStatistics statistics);

  Map<dynamic, dynamic>? loadAchievementState(String id);

  Future<void> saveAchievementState(
      String id, {
        required bool unlocked,
        DateTime? unlockedAt,
      });
}