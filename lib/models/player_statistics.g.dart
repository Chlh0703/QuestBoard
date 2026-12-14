// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_statistics.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlayerStatisticsAdapter extends TypeAdapter<PlayerStatistics> {
  @override
  final int typeId = 4;

  @override
  PlayerStatistics read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlayerStatistics(
      tasksCompletedMain: fields[5] == null ? 0 : fields[5] as int,
      tasksCompletedOverlay: fields[6] == null ? 0 : fields[6] as int,
      experienceLost: fields[7] == null ? 0 : fields[7] as int,
      energySpent: fields[8] == null ? 0 : fields[8] as int,
      levelsSolved: fields[9] == null ? 0 : fields[9] as int,
      overlayShows: fields[10] == null ? 0 : fields[10] as int,
      healthLost: fields[11] == null ? 0 : fields[11] as int,
      healthRecovered: fields[12] == null ? 0 : fields[12] as int,
      createdQuestsByType: (fields[4] as List?)?.cast<int>(),
      completedQuestsByType: (fields[0] as List?)?.cast<int>(),
      totalExperienceEarned: fields[1] as int,
      questsCreated: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, PlayerStatistics obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.completedQuestsByType)
      ..writeByte(1)
      ..write(obj.totalExperienceEarned)
      ..writeByte(2)
      ..write(obj.questsCreated)
      ..writeByte(4)
      ..write(obj.createdQuestsByType)
      ..writeByte(5)
      ..write(obj.tasksCompletedMain)
      ..writeByte(6)
      ..write(obj.tasksCompletedOverlay)
      ..writeByte(7)
      ..write(obj.experienceLost)
      ..writeByte(8)
      ..write(obj.energySpent)
      ..writeByte(9)
      ..write(obj.levelsSolved)
      ..writeByte(10)
      ..write(obj.overlayShows)
      ..writeByte(11)
      ..write(obj.healthLost)
      ..writeByte(12)
      ..write(obj.healthRecovered);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayerStatisticsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
