import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:quest_board/models/task_model.dart';
import 'package:quest_board/services/player_achievements.dart';
import 'package:quest_board/services/player_service.dart';
import 'package:quest_board/services/game_service.dart';
import 'package:quest_board/services/quest_notification_scheduler.dart';
import 'package:quest_board/services/quest_overlay_notifier.dart';
import 'package:quest_board/services/repeated_quest_service.dart';

import '../repositories/quest_repository.dart';
import '../models/quest_model.dart';
import '../models/tutorial_quest.dart';

class QuestService extends ChangeNotifier {
  final QuestOverlayNotifier _overlayNotifier;
  final QuestRepository _questRepository;
  final PlayerService _playerService;
  final PlayerAchievements _playerAchievements;
  final GameService _gameService;
  final QuestNotificationScheduler _notificationScheduler;

  final List<QuestModel> _quests = [];
  final List<QuestModel> _archivedQuests = [];

  static bool _notificationsEnabled = true;

  static QuestService? _instance;

  Timer? _repeatTimer;

  QuestService(
    this._playerService,
    this._playerAchievements, {
    required this._gameService,
    required this._overlayNotifier,
    required this._questRepository,
    required this._notificationScheduler,
  }){
    _instance = this;
  }

  List<QuestModel> get quests => List.unmodifiable(_quests);
  List<QuestModel> get archivedQuests => List.unmodifiable(_archivedQuests);
  static bool get notificationsEnabled => _notificationsEnabled;

  static void initializeNotificationsEnabled(bool enabled) {
    _notificationsEnabled = enabled;
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    if (enabled == _notificationsEnabled) return;

    final service = _instance;
    if (service == null) {
      throw StateError('QuestService aún no se ha creado.');
    }

    await service._notificationScheduler.setEnabled(enabled, service._quests);
    _notificationsEnabled = enabled;
  }

  Future<void> initialize() async {
    await loadQuests();
    int totalQuests = _playerService.statistics.completedQuestsByType.fold(0, (sum, value) => sum + value);
    if (totalQuests == 0) {
      _quests.add(createTutorialQuest());
      await _questRepository.saveAllQuests(_quests);
    }
    await _notificationScheduler.setEnabled(_notificationsEnabled, _quests);
    await _updateRepeatedQuests();
    _repeatTimer = Timer.periodic(const Duration(minutes: 1), (_) async {
      await _updateRepeatedQuests();
    });
  }

  Future<void> loadQuests() async {
    _quests
      ..clear()
      ..addAll(await _questRepository.getAll());
    _archivedQuests
      ..clear()
      ..addAll(await _questRepository.getArchived());
    notifyListeners();
  }

  Future<void> syncOverlay() async {
    await _overlayNotifier.questsChanged(List.unmodifiable(_quests));
  }

  Future<void> _updateRepeatedQuests() async {
    final now = DateTime.now();

    for (final quest in _quests.where((q) => q.classification == 3).toList()) {
      if (quest.startDate == null || quest.dueDate == null) {
        continue;
      }

      if (RepeatedQuestService.shouldArchive(quest, now)) {
        await archiveQuest(quest);
        continue;
      }

      final intervalsPassed = RepeatedQuestService.getMissedIntervals(
        quest,
        now,
      );

      if (intervalsPassed == 0) continue;

      if (await _playerService.takeDamage(intervalsPassed)) {
        await _gameService.resetProgress();
      }

      RepeatedQuestService.updateRepeatDates(quest, intervalsPassed);
      await _saveAndSync();
      await _notificationScheduler.syncQuest(quest, currentQuests: _quests);
    }
  }

  Future<void> _saveAndSync() async {
    await _questRepository.saveAllQuests(_quests);
    await _questRepository.saveArchived(_archivedQuests);
    await _playerService.saveAndSync();

    await syncOverlay();
    notifyListeners();
  }

  Future<void> addQuest(QuestModel quest) async {
    _quests.add(quest);
    _playerService.statistics.tasksCompletedMain += quest.tasks.where((task) => task.completed).length;
    _playerService.statistics.registerQuestCreated(quest.classification);
    await _saveAndSync();
    await _notificationScheduler.syncQuest(quest, currentQuests: _quests);
  }

  Future<void> archiveQuest(QuestModel quest) async {
    if (_quests.contains(quest)) {
      final questCopy = QuestModel.fromMap(quest.toMap());
      _archivedQuests.add(questCopy);
      _quests.remove(quest);
      await _saveAndSync();
      await _notificationScheduler.cancelQuest(quest);
    }
  }

  Future<void> restoreQuest(QuestModel quest) async {
    if (_archivedQuests.contains(quest)) {
      final questCopy = QuestModel.fromMap(quest.toMap());
      _quests.add(questCopy);
      _archivedQuests.remove(quest);
      await _saveAndSync();
      await _notificationScheduler.syncQuest(questCopy, currentQuests: _quests);
    }
  }

  Future<void> removeArchivedQuest(QuestModel quest) async {
    if (_archivedQuests.remove(quest)) {
      await _saveAndSync();
    }
  }

  Future<void> updateQuest(
    String questId, {
    // Quest
    String? newTitle,
    int? newExpReward,
    bool togglePause = false,
    int? newClassification,
    DateTime? newDueDate,
    DateTime? newStartDate,
    DateTime? newRepeatEnd,
    int? newReminderMinutesBefore,
    // Tasks
    List<TaskModel>? newTasks,
    String? taskId,
    bool decrease = false,
    bool fromOverlay = false,
  }) async {
    final quest = _quests.cast<QuestModel?>().firstWhere(
      (q) => q?.id == questId,
      orElse: () => null,
    );

    if (quest == null) return;

    // Quest
    if (newTitle != null) quest.setTitle(newTitle);

    if (newExpReward != null) quest.setExperienceReward(newExpReward);

    if (togglePause) quest.togglePaused();

    if (newClassification != null) quest.setClassification(newClassification);

    if (newDueDate != null) {
      for (final task in quest.tasks) {
        if (task.dueDate != null && task.dueDate!.isAfter(newDueDate)) {
          task.setDueDate(newDueDate);
        }
      }
      quest.setDueDate(newDueDate);
    }

    if (newStartDate != null) quest.setStartDate(newStartDate);

    if (newRepeatEnd != null &&
        quest.dueDate != null &&
        newRepeatEnd.isAfter(quest.dueDate!)) {
      quest.setRepeatEnd(newRepeatEnd);
    }

    if (newReminderMinutesBefore != null) quest.setReminderMinutesBefore(newReminderMinutesBefore);

    // Tasks
    if (newTasks != null) {
      // Reemplazar toda la lista
      final previouslyCompleted = quest.tasks.where((t) => t.completed).map((t) => t.id).toSet();
      _playerService.statistics.tasksCompletedMain += newTasks
          .where((t) => t.completed && !previouslyCompleted.contains(t.id)).length;
      quest.setTasks(newTasks);
    } else if (taskId != null) {
      // Modificar una Task concreta
      final task = quest.tasks.where((t) => t.id == taskId).firstOrNull;
      if (task == null) return;
      final wasCompleted = task.completed;
      final completionChanged = quest.taskTapped(taskId, decrease: decrease);
      if (!wasCompleted && task.completed) {
        if (fromOverlay) {
          _playerService.statistics.tasksCompletedOverlay++;
        } else {
          _playerService.statistics.tasksCompletedMain++;
        }
      }

      if (completionChanged) {
        if (quest.completed) {
          await _playerService.addExperience(quest.experienceReward);
          await _gameService.addEnergy((quest.experienceReward * 0.1).truncate());
          if (!quest.paused) quest.togglePaused();
          _playerService.statistics.registerQuestCompleted(
            quest.classification,
            true,
          );
        } else {
          await _playerService.addExperience(-quest.experienceReward);
          await _gameService.addEnergy(-(quest.experienceReward * 0.1).truncate());
          _playerService.statistics.registerQuestCompleted(
            quest.classification,
            false,
          );
        }
      }
    }
    await _saveAndSync();
    await _notificationScheduler.syncQuest(quest, currentQuests: _quests);
    await _playerAchievements.checkAchievements();
  }

  @override
  void dispose() {
    _repeatTimer?.cancel();
    super.dispose();
  }
}