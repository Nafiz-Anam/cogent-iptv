import 'package:hive_flutter/hive_flutter.dart';

part 'channel.g.dart';

@HiveType(typeId: 0)
class Channel extends HiveObject {
  Channel({
    required this.id,
    required this.name,
    required this.groupTitle,
    required this.tvgId,
    required this.tvgName,
    required this.logoUrl,
    required this.streamUrl,
    required this.sortOrder,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String groupTitle;

  @HiveField(3)
  final String tvgId;

  @HiveField(4)
  final String tvgName;

  @HiveField(5)
  final String logoUrl;

  @HiveField(6)
  final String streamUrl;

  @HiveField(7)
  final int sortOrder;

  String get displayName => tvgName.isNotEmpty ? tvgName : name;

  Channel copyWith({
    String? id,
    String? name,
    String? groupTitle,
    String? tvgId,
    String? tvgName,
    String? logoUrl,
    String? streamUrl,
    int? sortOrder,
  }) {
    return Channel(
      id: id ?? this.id,
      name: name ?? this.name,
      groupTitle: groupTitle ?? this.groupTitle,
      tvgId: tvgId ?? this.tvgId,
      tvgName: tvgName ?? this.tvgName,
      logoUrl: logoUrl ?? this.logoUrl,
      streamUrl: streamUrl ?? this.streamUrl,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Channel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          streamUrl == other.streamUrl;

  @override
  int get hashCode => id.hashCode ^ streamUrl.hashCode;

  @override
  String toString() => 'Channel(id: $id, name: $name, group: $groupTitle)';
}
