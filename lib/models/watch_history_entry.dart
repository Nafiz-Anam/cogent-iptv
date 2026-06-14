import 'package:hive_flutter/hive_flutter.dart';

part 'watch_history_entry.g.dart';

@HiveType(typeId: 1)
class WatchHistoryEntry extends HiveObject {
  WatchHistoryEntry({
    required this.channelId,
    required this.channelName,
    required this.logoUrl,
    required this.streamUrl,
    required this.groupTitle,
    required this.watchedAt,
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
  final DateTime watchedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WatchHistoryEntry &&
          runtimeType == other.runtimeType &&
          channelId == other.channelId;

  @override
  int get hashCode => channelId.hashCode;
}
