import 'package:hive_flutter/hive_flutter.dart';

part 'favorite_entry.g.dart';

@HiveType(typeId: 2)
class FavoriteEntry extends HiveObject {
  FavoriteEntry({
    required this.channelId,
    required this.channelName,
    required this.logoUrl,
    required this.streamUrl,
    required this.groupTitle,
    required this.addedAt,
  });

  @HiveField(0)
  final String channelId;

  @HiveField(1)
  final String channelName;

  @HiveField(2)
  final String logoUrl;

  @HiveField(3)
  final String streamUrl;

  @HiveField(4)
  final String groupTitle;

  @HiveField(5)
  final DateTime addedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteEntry &&
          runtimeType == other.runtimeType &&
          channelId == other.channelId;

  @override
  int get hashCode => channelId.hashCode;
}
