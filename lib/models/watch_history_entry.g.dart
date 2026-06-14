// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watch_history_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WatchHistoryEntryAdapter extends TypeAdapter<WatchHistoryEntry> {
  @override
  final int typeId = 1;

  @override
  WatchHistoryEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WatchHistoryEntry(
      channelId: fields[0] as String,
      channelName: fields[1] as String,
      logoUrl: fields[2] as String,
      streamUrl: fields[3] as String,
      groupTitle: fields[4] as String,
      watchedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WatchHistoryEntry obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.channelId)
      ..writeByte(1)
      ..write(obj.channelName)
      ..writeByte(2)
      ..write(obj.logoUrl)
      ..writeByte(3)
      ..write(obj.streamUrl)
      ..writeByte(4)
      ..write(obj.groupTitle)
      ..writeByte(5)
      ..write(obj.watchedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WatchHistoryEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
