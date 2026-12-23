import 'package:cupertino_ui/cupertino_ui.dart';

import '../models/player_statistics.dart';
import '../models/quest_model.dart';
import '../models/task_model.dart';
import '../services/player_achievements.dart';
import '../services/quest_notification_scheduler.dart';
import '../services/quest_service.dart';
import '../services/reward_service.dart';

class QuestController {
  final QuestService _questService;
  final RewardService _rewardService;
  final PlayerStatistics _statistics;
  final PlayerAchievements _playerAchievements;
  final QuestNotificationScheduler _notificationScheduler;

  QuestController(
      this._questService, {
        required this._rewardService,
        required this._statistics,
        required this._playerAchievements,
        required this._notificationScheduler,
      });

  List<QuestModel> get quests => _questService.quests;
  List<QuestModel> get archivedQuests => _questService.archivedQuests;

  Listenable get listenable => _questService;

  Future<void> syncOverlay() {
    return _questService.syncOverlay();
  }

  Future<void> addQuest(QuestModel quest) {
    return _questService.addQuest(quest);
  }

  Future<void> updateQuest(String questId, {
    String? newTitle,
    int? newExpReward,
    int? newClassification,
    DateTime? newDueDate,
    DateTime? newRepeatEnd,
    List<TaskModel>? newTasks,
    int? newReminderMinutesBefore,
  }) async {
    final quest = _questService.getQuestById(questId);
    if (quest == null) return;

    final wasCompleted = quest.completed;
    final previousReward = quest.experienceReward;
    final previousClassification = quest.classification;

    _questService.editQuest(
      quest,
      newTitle: newTitle,
      newExpReward: newExpReward,
      newClassification: newClassification,
      newDueDate: newDueDate,
      newRepeatEnd: newRepeatEnd,
      newTasks: newTasks,
      newReminderMinutesBefore: newReminderMinutesBefore,
    );

    if (wasCompleted != quest.completed) {
      await _handleQuestCompletion(quest, previousReward: previousReward, previousClassification: previousClassification);
    }

    await _finalizeQuestUpdate(quest);
  }



  Future<void> toggleQuestPin(String questId) async {
    final quest = _questService.getQuestById(questId);
    if (quest == null) return;
    await _questService.toggleQuestPin(quest);
  }

  Future<void> archiveQuest(QuestModel quest) {
    return _questService.archiveQuest(quest);
  }

  Future<void> restoreQuest(QuestModel quest) {
    return _questService.restoreQuest(quest);
  }

  Future<void> removeArchivedQuest(QuestModel quest) {
    return _questService.removeArchivedQuest(quest);
  }

  Future<void> completeTask(String questId, String taskId, {
        bool decrease = false,
        bool fromOverlay = false,
      }) async {
    final quest = _questService.getQuestById(questId);
    if (quest == null) return;

    final result = _questService.toggleTask(
      quest,
      taskId,
      decrease: decrease,
    );

    if (result == null) return;

    if (result.taskCompleted) {
      _statistics.registerTasksCompleted(
        fromOverlay: fromOverlay,
      );
    }

    if (result.questChanged) {
      await _handleQuestCompletion(quest);
    }
    await _finalizeQuestUpdate(quest);
  }


  Future<void> _handleQuestCompletion(QuestModel quest, {int? previousReward,  int? previousClassification,}) async {
    if (quest.completed) {
      await _rewardService.grantReward(quest.experienceReward);

      if (quest.pinned) quest.togglePinned();
    } else {
      await _rewardService.revokeReward(
        previousReward ?? quest.experienceReward,
      );
    }

    _statistics.registerQuestCompleted(
      quest.completed
          ? quest.classification
          : previousClassification ?? quest.classification,
      quest.completed,
    );
  }

  Future<void> _finalizeQuestUpdate(QuestModel quest) async {
    await _questService.saveChanges();

    await _notificationScheduler.syncQuest(
      quest,
      currentQuests: _questService.quests,
    );

    await _playerAchievements.checkAchievements();
  }
}