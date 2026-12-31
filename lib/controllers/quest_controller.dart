import 'package:cupertino_ui/cupertino_ui.dart';

import 'dart:async';

import '../models/quest_model.dart';
import '../models/task_model.dart';
import '../services/achievements_service.dart';
import '../services/quest_notification_scheduler.dart';
import '../services/quest_service.dart';
import '../services/reward_service.dart';
import '../services/player_service.dart';
import '../services/statistics_service.dart';
import '../services/repeated_quest_service.dart';


class QuestController {
  Timer? _repeatTimer;
  bool _isUpdatingRepeatedQuests = false;

  final QuestService _questService;
  final RewardService _rewardService;
  final PlayerService _playerService;
  final StatisticsService _statisticsService;
  final Future<void> Function() _resetGameProgress;
  final AchievementsService _achievementsService;
  final QuestNotificationScheduler _notificationScheduler;

  QuestController(this._questService, {
        required this._rewardService,
        required this._playerService,
        required this._statisticsService,
        required this._resetGameProgress,
        required this._achievementsService,
        required this._notificationScheduler,
      });

  List<QuestModel> get quests => _questService.quests;
  List<QuestModel> get archivedQuests => _questService.archivedQuests;
  Listenable get listenable => _questService;
  bool get notificationsEnabled => _notificationScheduler.enabled;

  Future<void> initialize({required bool notificationsEnabled}) async {
    _repeatTimer?.cancel();

    await _notificationScheduler.setEnabled(notificationsEnabled, quests,);

    await _updateRepeatedQuests();
    _repeatTimer = Timer.periodic(const Duration(minutes: 1), (_) async {
        if (_isUpdatingRepeatedQuests) return;
        _isUpdatingRepeatedQuests = true;
        try {
          await _updateRepeatedQuests();
        } finally {
          _isUpdatingRepeatedQuests = false;
        }
      },
    );
  }

  Future<void> syncOverlay() {
    return _questService.syncOverlay();
  }

  Future<void> addQuest(QuestModel quest) async {
    _questService.addQuest(quest);
    _statisticsService.registerQuestCreated(quest.classification);
    await _statisticsService.saveStatistics();
    await _finalizeQuestUpdate(quest);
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

  Future<void> _updateRepeatedQuests() async {
    final now = DateTime.now();

    for (final quest in quests.where((quest) => quest.classification == 3).toList()) {
      if (quest.startDate == null || quest.dueDate == null) continue;

      if (RepeatedQuestService.shouldArchive(quest, now)) {
        await archiveQuest(quest);
        continue;
      }

      final intervalsPassed = RepeatedQuestService.getMissedIntervals(quest, now);

      if (intervalsPassed == 0) continue;

      final penalty = RepeatedQuestService.calculatePenalty(quest, intervalsPassed);

      if (penalty > 0) {
        if (await _playerService.takeDamage(penalty)) {
          await _resetGameProgress();
        }
      }

      quest.resetProgress();
      RepeatedQuestService.updateRepeatDates(quest, intervalsPassed);
      await _finalizeQuestUpdate(quest);
    }
  }

  Future<void> toggleQuestPin(QuestModel quest) async {
    await _questService.toggleQuestPin(quest);
  }

  Future<void> archiveQuest(QuestModel quest) async {
    if(_questService.archiveQuest(quest)) {
      await _finalizeQuestUpdate(quest, cancelNotifications: true);
    }
  }

  Future<void> restoreQuest(QuestModel quest) async {
    if(_questService.restoreQuest(quest)) {
      await _finalizeQuestUpdate(quest);
    }
  }

  Future<void> removeArchivedQuest(QuestModel quest) async {
    if(_questService.removeArchivedQuest(quest)){
      await _questService.saveAndSync();
    }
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
      _statisticsService.registerTasksCompleted(
        fromOverlay: fromOverlay,
      );
    }

    if (result.questChanged) {
      await _handleQuestCompletion(quest);
    } else if (result.taskCompleted) {
      await _statisticsService.saveStatistics();
    }
    await _finalizeQuestUpdate(quest);
  }

  Future<void> _handleQuestCompletion(QuestModel quest, {int? previousReward,  int? previousClassification,}) async {
    _statisticsService.registerQuestCompleted(
      quest.completed
          ? quest.classification
          : previousClassification ?? quest.classification,
      quest.completed,
    );

    if (quest.completed) {
      await _rewardService.grantReward(quest.experienceReward);

      if (quest.pinned) quest.togglePinned();
    } else {
      await _rewardService.revokeReward(
        previousReward ?? quest.experienceReward,
      );
    }
  }

  Future<void> _finalizeQuestUpdate(QuestModel quest, {bool cancelNotifications = false,}) async {
    await _questService.saveAndSync();

    if (cancelNotifications) {
      await _notificationScheduler.cancelQuest(quest);
    } else {
      await _notificationScheduler.syncQuest(
        quest,
        currentQuests: _questService.quests,
      );
    }

    await _achievementsService.checkAchievements();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _notificationScheduler.setEnabled(enabled, quests,);
  }

  void dispose() { _repeatTimer?.cancel(); }
}