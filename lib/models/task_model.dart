import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

part 'task_model.g.dart';

@HiveType(typeId: 3)
class TaskModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String _title;

  @HiveField(2)
  bool _completed;

  @HiveField(3)
  DateTime? _dueDate;

  @HiveField(4)
  int? _currentCount;

  @HiveField(5)
  int? _targetCount;

  @HiveField(6)
  String? _description;

  TaskModel({
    String? id,
    required this._title,
    this._completed = false,
    this._dueDate,
    this._currentCount,
    this._targetCount,
    this._description,
  })  : id = id ?? const Uuid().v4();

  String get title => _title;
  bool get completed => _targetCount == null ? _completed : (_currentCount ?? 0) >= _targetCount!;
  DateTime? get dueDate => _dueDate;
  int? get currentCount => _currentCount;
  int? get targetCount => _targetCount;
  String? get description => _description;

  void setTitle(String newTitle) => _title = newTitle;
  void setDueDate(DateTime? newDueDate) => _dueDate = newDueDate;
  void setCurrentCount(int? newCurrentCount) => _currentCount = newCurrentCount;
  void setTargetCount(int? newTargetCount) => _targetCount = newTargetCount;
  void setDescription(String? newDescription) => _description = newDescription;

  void setCompletion({bool? newCompletion}) {
    if (newCompletion != null) {
      _completed = newCompletion;
    }else {
      _completed = !_completed;
    }
  }

  void resetProgress() {
    _completed = false;
    if (_targetCount != null) {
      _currentCount = 0;
    }
  }
}