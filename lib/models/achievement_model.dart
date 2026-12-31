class AchievementModel {
  final String id;
  final String title;
  final String description;
  final int target;

  final int Function() progressGetter;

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

  int getProgress() {
    final progress = progressGetter();

    return progress < 0 ? 0 : progress;
  }

  int getDisplayedProgress() {
    final progress = getProgress();

    return progress > target ? target : progress;
  }

  double getProgressPercentage() {
    if (target <= 0) return 1.0;

    return (getProgress() / target).clamp(0.0, 1.0);
  }

  bool canUnlock() {
    if (unlocked) return false;

    return getProgress() >= target;
  }

  void unlock() {
    if (unlocked) return;

    unlocked = true;
    unlockedAt = DateTime.now();
  }
}
