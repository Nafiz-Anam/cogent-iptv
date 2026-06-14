import 'package:hive_flutter/hive_flutter.dart';
import 'channel.dart';

part 'cached_playlist.g.dart';

@HiveType(typeId: 3)
class CachedPlaylist extends HiveObject {
  CachedPlaylist({
    required this.channels,
    required this.cachedAt,
    required this.checksum,
    required this.totalCount,
  });

  @HiveField(0)
  final List<Channel> channels;

  @HiveField(1)
  final DateTime cachedAt;

  @HiveField(2)
  final String checksum;

  @HiveField(3)
  final int totalCount;

  bool isExpired(int ttlHours) {
    final expiry = cachedAt.add(Duration(hours: ttlHours));
    return DateTime.now().isAfter(expiry);
  }
}
