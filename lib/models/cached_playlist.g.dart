// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_playlist.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CachedPlaylistAdapter extends TypeAdapter<CachedPlaylist> {
  @override
  final int typeId = 3;

  @override
  CachedPlaylist read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CachedPlaylist(
      channels: (fields[0] as List).cast<Channel>(),
      cachedAt: fields[1] as DateTime,
      checksum: fields[2] as String,
      totalCount: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, CachedPlaylist obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.channels)
      ..writeByte(1)
      ..write(obj.cachedAt)
      ..writeByte(2)
      ..write(obj.checksum)
      ..writeByte(3)
      ..write(obj.totalCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CachedPlaylistAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
