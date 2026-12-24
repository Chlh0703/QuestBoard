import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:quest_board/models/task_model.dart';
import 'package:quest_board/services/player_service.dart';
import 'package:quest_board/services/quest_notification_scheduler.dart';
import 'package:quest_board/services/quest_overlay_notifier.dart';

import '../repositories/quest_repository.dart';
import '../models/quest_model.dart';
import '../models/tutorial_quest.dart';

class QuestService extends ChangeNotifier {
  final QuestOverlayNotifier _overlayNotifier;
  final QuestRepository _questRepository;
  final PlayerService _playerService;
  final QuestNotificationScheduler _notificationScheduler;

  final List<QuestModel> _quests = [];
  final List<QuestModel> _archivedQuests = [];

  static bool _notificationsEnabled = true;

  static QuestService? _instance;

  QuestService(
    this._playerService,{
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
    if (_quests.isEmpty && _archivedQuests.isEmpty && _playerService.statistics.questsCreated == 0) {
      _quests.add(createTutorialQuest());
      await _questRepository.saveAllQuests(_quests);
    }
    await _notificationScheduler.setEnabled(_notificationsEnabled, _quests);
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

  Future<void> saveAndSync() async {
    await _questRepository.saveAllQuests(_quests);
    await _questRepository.saveArchived(_archivedQuests);
    await _playerService.saveAndSync();

    await syncOverlay();
    notifyListeners();
  }

  QuestModel? getQuestById(String questId) {
    return _quests.where((quest) => quest.id == questId).firstOrNull;
  }

  void addQuest(QuestModel quest) {
    _quests.add(quest);
  }

  bool archiveQuest(QuestModel quest) {
    if (_quests.contains(quest)) {
      final questCopy = QuestModel.fromMap(quest.toMap());
      _archivedQuests.add(questCopy);
      _quests.remove(quest);
      return true;
    }
    return false;
  }

  bool restoreQuest(QuestModel quest) {
    if (_archivedQuests.contains(quest)) {
      final questCopy = QuestModel.fromMap(quest.toMap());
      _quests.add(questCopy);
      _archivedQuests.remove(quest);
      return true;
    }
    return false;
  }

  bool removeArchivedQuest(QuestModel quest) {
    if (_archivedQuests.remove(quest)) {
      return true;
    }
    return false;
  }

  Future<void> toggleQuestPin(QuestModel quest) async {
    quest.togglePinned();
    await saveAndSync();
  }

  ({bool taskCompleted, bool questChanged})? toggleTask(QuestModel quest, String taskId, {bool decrease = false,}) {
    final task = quest.tasks
        .where((task) => task.id == taskId)
        .firstOrNull;

    if (task == null) return null;

    final wasCompleted = task.completed;

    final questChanged = quest.taskTapped(
      taskId,
      decrease: decrease,
    );

    return (
    taskCompleted: !wasCompleted && task.completed,
    questChanged: questChanged,
    );
  }

  void editQuest(
      QuestModel quest, {
        String? newTitle,
        int? newExpReward,
        int? newClassification,
        DateTime? newDueDate,
        DateTime? newStartDate,
        DateTime? newRepeatEnd,
        int? newReminderMinutesBefore,
        List<TaskModel>? newTasks,
      }) {

    // Quest
    if (newTitle != null) quest.setTitle(newTitle);

    if (newExpReward != null) quest.setExperienceReward(newExpReward);

    if (newClassification != null) quest.setClassification(newClassification);

    if (newTasks != null) {
      quest.setTasks(newTasks);
    }

    if (newDueDate != null) {
      for (final task in quest.tasks) {
        if (task.dueDate != null && task.dueDate!.isAfter(newDueDate)) {
          task.setDueDate(newDueDate);
        }
      }
      quest.setDueDate(newDueDate);
    }

    if (newStartDate != null) quest.setStartDate(newStartDate);

    if (newRepeatEnd != null && quest.dueDate != null && newRepeatEnd.isAfter(quest.dueDate!)) {
      quest.setRepeatEnd(newRepeatEnd);
    }

    if (newReminderMinutesBefore != null) quest.setReminderMinutesBefore(newReminderMinutesBefore);
  }
}
