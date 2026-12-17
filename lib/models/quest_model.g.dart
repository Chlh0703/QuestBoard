// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quest_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class QuestModelAdapter extends TypeAdapter<QuestModel> {
  @override
  final int typeId = 1;

  @override
  QuestModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuestModel(
      id: fields[0] as String?,
      title: fields[1] as String,
      experienceReward: fields[3] as int,
      completed: fields[2] as bool,
      pinned: fields[11] as bool? ?? !(fields[4] as bool? ?? false),
      classification: fields[5] as int,
      dueDate: fields[6] as DateTime?,
      startDate: fields[7] as DateTime?,
      repeatEnd: fields[8] as DateTime?,
      reminderMinutesBefore: fields[10] as int? ?? 120,
    ).._tasks = (fields[9] as List).cast<TaskModel>();
  }

  @override
  void write(BinaryWriter writer, QuestModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj._title)
      ..writeByte(2)
      ..write(obj._completed)
      ..writeByte(3)
      ..write(obj._experienceReward)
      ..writeByte(11)
      ..write(obj._pinned)
      ..writeByte(5)
      ..write(obj._classification)
      ..writeByte(6)
      ..write(obj._dueDate)
      ..writeByte(7)
      ..write(obj._startDate)
      ..writeByte(8)
      ..write(obj._repeatEnd)
      ..writeByte(9)
      ..write(obj._tasks)
      ..writeByte(10)
      ..write(obj._reminderMinutesBefore);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuestModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
