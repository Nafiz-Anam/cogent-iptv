import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../models/cached_playlist.dart';
import '../../models/channel.dart';
import '../../models/favorite_entry.dart';
import '../../models/watch_history_entry.dart';

class HiveService {
  HiveService._();
  static final HiveService instance = HiveService._();

  Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(AppConstants.hiveTypeChannel)) {
      Hive.registerAdapter(ChannelAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.hiveTypeWatchHistory)) {
      Hive.registerAdapter(WatchHistoryEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.hiveTypeFavorite)) {
      Hive.registerAdapter(FavoriteEntryAdapter());
    }
    if (!Hive.isAdapterRegistered(AppConstants.hiveTypeCachedPlaylist)) {
      Hive.registerAdapter(CachedPlaylistAdapter());
    }

    // Open boxes
    await Future.wait([
      Hive.openBox<CachedPlaylist>(AppConstants.boxPlaylistCache),
      Hive.openBox<FavoriteEntry>(AppConstants.boxFavorites),
      Hive.openBox<WatchHistoryEntry>(AppConstants.boxWatchHistory),
      Hive.openBox<dynamic>(AppConstants.boxAppSettings),
    ]);
  }

  Future<void> closeAll() async {
    await Hive.close();
  }
}
