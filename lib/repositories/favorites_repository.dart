import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../models/channel.dart';
import '../models/favorite_entry.dart';
import 'interfaces/i_favorites_repository.dart';

class FavoritesRepository implements IFavoritesRepository {
  Box<FavoriteEntry> get _box =>
      Hive.box<FavoriteEntry>(AppConstants.boxFavorites);

  @override
  List<FavoriteEntry> getAll() {
    return _box.values.toList()
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
  }

  @override
  Future<void> add(Channel channel) async {
    try {
      if (isFavorite(channel.id)) return;
      final entry = FavoriteEntry(
        channelId: channel.id,
        channelName: channel.displayName,
        logoUrl: channel.logoUrl,
        streamUrl: channel.streamUrl,
        groupTitle: channel.groupTitle,
        addedAt: DateTime.now(),
      );
      await _box.put(channel.id, entry);
    } catch (e, st) {
      throw StorageException(
        message: 'Failed to add favorite: $e',
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> remove(String channelId) async {
    try {
      await _box.delete(channelId);
    } catch (e, st) {
      throw StorageException(
        message: 'Failed to remove favorite: $e',
        stackTrace: st,
      );
    }
  }

  @override
  bool isFavorite(String channelId) => _box.containsKey(channelId);

  @override
  Stream<List<FavoriteEntry>> watch() {
    return _box.watch().map((_) => getAll());
  }
}
