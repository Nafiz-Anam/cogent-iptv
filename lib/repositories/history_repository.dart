import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/channel.dart';
import '../models/watch_history_entry.dart';
import 'interfaces/i_history_repository.dart';

class HistoryRepository implements IHistoryRepository {
  Box<WatchHistoryEntry> get _box =>
      Hive.box<WatchHistoryEntry>(AppConstants.boxWatchHistory);

  @override
  List<WatchHistoryEntry> getRecent({int limit = 20}) {
    final entries = _box.values.toList()
      ..sort((a, b) => b.watchedAt.compareTo(a.watchedAt));
    return entries.take(limit).toList();
  }

  @override
  Future<void> record(Channel channel) async {
    try {
      // Remove existing entry for this channel (to re-insert at top)
      final existing = _box.values
          .where((e) => e.channelId == channel.id)
          .toList();
      for (final e in existing) {
        await e.delete();
      }

      // Prune old entries beyond retention window
      await _pruneOldEntries();

      final entry = WatchHistoryEntry(
        channelId: channel.id,
        channelName: channel.displayName,
        logoUrl: channel.logoUrl,
        streamUrl: channel.streamUrl,
        groupTitle: channel.groupTitle,
        watchedAt: DateTime.now(),
      );
      await _box.put(channel.id, entry);
    } catch (e, st) {
      throw StorageException(
        message: 'Failed to record watch history: $e',
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> clear() async {
    await _box.clear();
  }

  @override
  Stream<List<WatchHistoryEntry>> watch() {
    return _box.watch().map((_) => getRecent());
  }

  Future<void> _pruneOldEntries() async {
    final cutoff = DateTime.now().subtract(
      const Duration(days: AppConstants.watchHistoryRetentionDays),
    );
    final toDelete = _box.values
        .where((e) => e.watchedAt.isBefore(cutoff))
        .toList();

    // Also prune by count
    final all = _box.values.toList()
      ..sort((a, b) => b.watchedAt.compareTo(a.watchedAt));
    if (all.length >= AppConstants.maxWatchHistoryEntries) {
      toDelete.addAll(
        all.skip(AppConstants.maxWatchHistoryEntries - 1),
      );
    }

    for (final e in toDelete) {
      await e.delete();
    }
  }
}
