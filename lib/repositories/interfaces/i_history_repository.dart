import '../../models/channel.dart';
import '../../models/watch_history_entry.dart';

abstract interface class IHistoryRepository {
  List<WatchHistoryEntry> getRecent({int limit = 20});
  Future<void> record(Channel channel);
  Future<void> clear();
  Stream<List<WatchHistoryEntry>> watch();
}
