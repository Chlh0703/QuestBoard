import 'package:hive/hive.dart';

part 'player_model.g.dart';

@HiveType(typeId: 2)
class PlayerModel extends HiveObject {
  @HiveField(0)
  int experience;

  @HiveField(1)
  int level;

  @HiveField(2)
  int maxHealth;

  @HiveField(3)
  int currentHealth;

  PlayerModel({
    this.experience = 0,
    this.level = 1,
    this.maxHealth = 1,
    this.currentHealth = 1,
  });

  int experienceRequiredForNextLevel([int? level]){
    final currentLevel = level ?? this.level;
    return 100 + (currentLevel - 1) * 50;
  }

  int get totalExperience {
    var total = experience;
    for (var previous = 1; previous < level; previous++) {
      total += experienceRequiredForNextLevel(previous);
    }
    return total;
  }

  void addMaxHp(int amount){
    maxHealth += amount;
  }

  bool addHp(int amount){
    currentHealth += amount;
    if (currentHealth > maxHealth) currentHealth = maxHealth;
    if (currentHealth <= 0){
      level = 1;
      experience = 0;
      maxHealth = 1;
      currentHealth = maxHealth;
      return true;
    }
    return false;
  }

  void addExperience(int amount){
    experience += amount;
    if (experience >= 0) {
      while (experience >= experienceRequiredForNextLevel()) {
        experience -= experienceRequiredForNextLevel();
        level++;
        maxHealth = 1 + (level ~/ 5);
        currentHealth = maxHealth;
      }
      return;
    }
    while (experience < 0) {
      level--;
      if (level < 1 && experience < 0) {
        experience = 0;
        level = 1;
        return;
      }
      experience += experienceRequiredForNextLevel(level);
    }
  }
}