import 'package:quest_board/models/player_statistics.dart';

class AchievementModel {
  final String id;
  final String title;
  final String description;
  final int target;

  final int Function(PlayerStatistics statistics) progressGetter;

  bool unlocked;
  DateTime? unlockedAt;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.progressGetter,
    this.unlocked = false,
    this.unlockedAt,
  });

  int getProgress(PlayerStatistics statistics) {
    final progress = progressGetter(statistics);

    return progress < 0 ? 0 : progress;
  }

  int getDisplayedProgress(PlayerStatistics statistics) {
    final progress = getProgress(statistics);

    return progress > target ? target : progress;
  }

  double getProgressPercentage(PlayerStatistics statistics) {
    if (target <= 0) return 1.0;

    return (getProgress(statistics) / target).clamp(0.0, 1.0);
  }

  bool canUnlock(PlayerStatistics statistics) {
    if (unlocked) return false;

    return getProgress(statistics) >= target;
  }

  void unlock() {
    if (unlocked) return;

    unlocked = true;
    unlockedAt = DateTime.now();
  }
}