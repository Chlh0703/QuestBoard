import 'package:hive/hive.dart';

part 'player_statistics.g.dart';

@HiveType(typeId: 4)
class PlayerStatistics {
  @HiveField(0)
  List<int> completedQuestsByType;

  @HiveField(1)
  int totalExperienceEarned;

  @HiveField(2)
  int questsCreated;

  @HiveField(4)
  List<int> createdQuestsByType;

  @HiveField(5, defaultValue: 0)
  int tasksCompletedMain;

  @HiveField(6, defaultValue: 0)
  int tasksCompletedOverlay;

  @HiveField(7, defaultValue: 0)
  int experienceLost;

  @HiveField(8, defaultValue: 0)
  int energySpent;

  @HiveField(9, defaultValue: 0)
  int levelsSolved;

  @HiveField(10, defaultValue: 0)
  int overlayShows;

  @HiveField(11, defaultValue: 0)
  int healthLost;

  @HiveField(12, defaultValue: 0)
  int healthRecovered;

  PlayerStatistics({
    this.tasksCompletedMain = 0,
    this.tasksCompletedOverlay = 0,
    this.experienceLost = 0,
    this.energySpent = 0,
    this.levelsSolved = 0,
    this.overlayShows = 0,
    this.healthLost = 0,
    this.healthRecovered = 0,

    List<int>? createdQuestsByType,
    List<int>? completedQuestsByType,
    this.totalExperienceEarned = 0,
    this.questsCreated = 0,
  }): createdQuestsByType = createdQuestsByType ?? [0, 0, 0],
      completedQuestsByType = completedQuestsByType ?? [0, 0, 0];

  int get totalQuestsCompleted =>
      completedQuestsByType.fold<int>(0, (total, count) => total + count);

  int get totalTasksCompleted => tasksCompletedMain + tasksCompletedOverlay;

  void registerQuestCreated(int classification) {
    if (classification < 1 || classification > 3) return;
    questsCreated++;
    createdQuestsByType[classification - 1]++;
  }

  void registerQuestCompleted(int classification, bool positive) {
    if (classification < 1 || classification > 3) return;

    final index = classification - 1;

    if (positive) {
      completedQuestsByType[index]++;
    } else if (completedQuestsByType[index] > 0) {
      completedQuestsByType[index]--;
    }
  }

  void registerTasksCompleted({int amount = 1, bool fromOverlay = false,}) {
    if (amount <= 0) return;
    if (fromOverlay) {
      tasksCompletedOverlay += amount;
    } else {
      tasksCompletedMain += amount;
    }
  }

  void registerExperienceChange(int amount) {
    if (amount >= 0) {
      totalExperienceEarned += amount;
    } else {
      experienceLost -= amount;
    }
  }

  void registerHealthLost(int amount) {
    if (amount > 0) healthLost += amount;
  }

  void registerHealthRecovered(int amount) {
    if (amount > 0) healthRecovered += amount;
  }

  void registerOverlayShown() {
    overlayShows++;
  }

  void registerLevelSolved() {
    levelsSolved++;
  }

  void updateEnergySpent(int totalEnergyUsed) {
    if (totalEnergyUsed >= 0) energySpent = totalEnergyUsed;
  }
}
