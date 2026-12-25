import 'package:quest_board/services/player_service.dart';

import '../controllers/game_controller.dart';

class RewardService {
  final PlayerService _playerService;
  final GameController _gameService;

  RewardService(this._playerService, this._gameService);

  Future<void> grantReward(int experience) async {
    await _playerService.addExperience(experience);
    await _gameService.addEnergy(_calculateEnergy(experience));
  }

  Future<void> revokeReward(int experience) async {
    await _playerService.addExperience(-experience);
    await _gameService.addEnergy(-_calculateEnergy(experience));
  }

  int _calculateEnergy(int experience) {
    return (experience * 0.1).truncate();
  }
}