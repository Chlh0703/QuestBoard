// Este doc describe una classe, en este caso Quest
import 'package:hive_flutter/hive_flutter.dart';
import 'package:quest_board/models/task_model.dart';
import 'package:uuid/uuid.dart';

part 'quest_model.g.dart';

@HiveType(typeId: 1)
class QuestModel extends HiveObject {
  static const int noReminder = -1;

  @HiveField(0)
  final String id;

  @HiveField(1)
  String _title;

  @HiveField(2)
  bool _completed;

  @HiveField(3)
  int _experienceReward;

  @HiveField(11)
  bool _pinned;

  @HiveField(5)
  int _classification; //0: Not_listed 1: Main, 2:Secondary, 3:Repetitive

  @HiveField(6)
  DateTime? _dueDate;

  @HiveField(7)
  DateTime? _startDate;

  @HiveField(8)
  DateTime? _repeatEnd;

  @HiveField(9)
  List<TaskModel> _tasks;

  @HiveField(10)
  int _reminderMinutesBefore;

  QuestModel({
    String? id,
    required this._title,
    required this._experienceReward,
    this._completed = false,
    this._pinned = true,
    this._classification = 0,
    this._dueDate,
    this._startDate,
    this._repeatEnd,
    List<TaskModel>? tasks,
    this._reminderMinutesBefore = 120,
  }) : id = id ?? const Uuid().v4(),
       _tasks = tasks ?? [];

  String get title => _title;
  bool get completed => _completed;
  bool get pinned => _pinned;
  int get experienceReward => _experienceReward;
  int get classification => _classification;
  DateTime? get dueDate => _dueDate;
  DateTime? get startDate => _startDate;
  DateTime? get repeatEnd => _repeatEnd;
  List<TaskModel> get tasks => List.unmodifiable(_tasks);
  int get reminderMinutesBefore => _reminderMinutesBefore;

  void setTitle(String newTitle) => _title = newTitle;
  void setExperienceReward(int newExperienceReward) => _experienceReward = newExperienceReward;
  void togglePinned() => _pinned = !_pinned;
  void setClassification(int newClassification) => _classification = newClassification;
  void setDueDate(DateTime? newDueDate) => _dueDate = newDueDate;
  void setStartDate(DateTime? newStartDate) => _startDate = newStartDate;
  void setRepeatEnd(DateTime? newRepeatEnd) => _repeatEnd = newRepeatEnd;
  void setReminderMinutesBefore(int minutes) => _reminderMinutesBefore = minutes;

  void setTasks(List<TaskModel> newTasks){
    _tasks = newTasks;
    _updateCompletion();
  }

  void _updateCompletion() {
    _completed = _tasks.isNotEmpty && _tasks.every((task) => task.completed);
  }

  void resetProgress() {
    for (final task in _tasks) {
      task.resetProgress();
    }
    _updateCompletion();
  }

  bool taskTapped(String taskId, {bool decrease = false}) {
    final task = _tasks.cast<TaskModel?>().firstWhere(
      (q) => q?.id == taskId,
      orElse: () => null,
    );

    if (task == null) return false;

    final previousCompleted = _completed;

    final target = task.targetCount;
    if (target != null) {
      var count = task.currentCount ?? 0;
      if (decrease) {
        if (count > 0) count--;
      } else if (count < target) {
        count++;
      }

      task.setCurrentCount(count);
      task.setCompletion(newCompletion: count == target);
    } else {
      task.setCompletion();
    }

    _updateCompletion();

    return previousCompleted != _completed;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': _title,
      'completed': completed,
      'experienceReward': _experienceReward,
      'pinned': _pinned,
      'classification': _classification,
      'dueDate': _dueDate?.toIso8601String(),
      'startDate': _startDate?.toIso8601String(),
      'repeatEnd': _repeatEnd?.toIso8601String(),
      'reminderMinutesBefore': _reminderMinutesBefore,
      'tasks': _tasks.map((task) {
        return {
          'id': task.id,
          'title': task.title,
          'completed': task.completed,
          'dueDate': task.dueDate?.toIso8601String(),
          'targetCount': task.targetCount,
          'currentCount': task.currentCount,
          'description': task.description,
        };
      }).toList(),
    };
  }

  factory QuestModel.fromMap(Map<String, dynamic> map) {
    final tasks = (map['tasks'] as List<dynamic>? ?? [])
        .map(
          (task) => TaskModel(
            id: task['id'],
            title: task['title'],
            completed: task['completed'] ?? false,
            dueDate: task['dueDate'] != null
                ? DateTime.parse(task['dueDate'])
                : null,
            targetCount: task['targetCount'],
            currentCount: task['currentCount'],
            description: task['description'],
          ),
        )
        .toList();
    return QuestModel(
      id: map['id'],
      title: map['title'],
      experienceReward: map['experienceReward'],
      completed: map['completed'],
      pinned: map['pinned'] as bool? ?? !(map['paused'] as bool? ?? false),
      classification: map['classification'] ?? 0,
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : null,
      startDate: map['startDate'] != null
          ? DateTime.parse(map['startDate'])
          : null,
      repeatEnd: map['repeatEnd'] != null
          ? DateTime.parse(map['repeatEnd'])
          : null,
      reminderMinutesBefore: map['reminderMinutesBefore'] ?? 120,
      tasks: tasks,
    );
  }
}
