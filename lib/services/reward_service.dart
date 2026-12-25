import 'package:quest_board/services/player_service.dart';

class RewardService {
  final PlayerService _playerService;
  final Future<void> Function(int) _addEnergy;

  RewardService(this._playerService, this._addEnergy);

  Future<void> grantReward(int experience) async {
    await _playerService.addExperience(experience);
    await _addEnergy(_calculateEnergy(experience));
  }

  Future<void> revokeReward(int experience) async {
    await _playerService.addExperience(-experience);
    await _addEnergy(-_calculateEnergy(experience));
  }

  int _calculateEnergy(int experience) {
    return (experience * 0.1).truncate();
  }
}