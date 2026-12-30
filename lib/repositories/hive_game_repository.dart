import '../models/game_model.dart';
import '../services/storage_service.dart';
import 'game_repository.dart';

class HiveGameRepository implements GameRepository {
  final StorageService _storage;

  HiveGameRepository(this._storage);

  @override
  Future<GameModel?> loadGame() {
    return _storage.loadGame();
  }

  @override
  Future<void> saveGame(GameModel game) {
    return _storage.saveGame(game);
  }
}