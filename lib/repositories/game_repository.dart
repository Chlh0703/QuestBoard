import '../models/game_model.dart';

abstract interface class GameRepository {
  Future<GameModel?> loadGame();

  Future<void> saveGame(GameModel game);
}