import '../models/player_model.dart';
import '../models/player_statistics.dart';
import '../services/storage_service.dart';
import 'player_repository.dart';

class HivePlayerRepository implements PlayerRepository {
  final StorageService _storage;

  HivePlayerRepository(this._storage);

  @override
  Future<PlayerModel> loadPlayer(){
    return _storage.loadPlayer();
  }

  @override
  Future<void> savePlayer(PlayerModel player) {
    return _storage.savePlayer(player);
  }

  @override
  Future<PlayerStatistics?> loadStatistics() {
    return _storage.loadStatistics();
  }

  @override
  Future<void> saveStatistics(PlayerStatistics statistics) {
    return _storage.saveStatistics(statistics);
  }

  @override
  Map<dynamic, dynamic>? loadAchievementState(String id) {
    return _storage.loadAchievementState(id);
  }

  @override
  Future<void> saveAchievementState(
      String id, {
        required bool unlocked,
        DateTime? unlockedAt,
      }) {
    return _storage.saveAchievementState(
      id,
      unlocked: unlocked,
      unlockedAt: unlockedAt,
    );
  }
}