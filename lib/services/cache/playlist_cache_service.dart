import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/logger.dart';
import '../../models/cached_playlist.dart';
import '../../models/channel.dart';

class PlaylistCacheService {
  PlaylistCacheService._();
  static final PlaylistCacheService instance = PlaylistCacheService._();

  static const _cacheKey = 'current';

  Box<CachedPlaylist> get _box =>
      Hive.box<CachedPlaylist>(AppConstants.boxPlaylistCache);

  /// Returns a valid (non-expired) cached playlist, or null if none exists.
  CachedPlaylist? getValidCache() {
    try {
      final cached = _box.get(_cacheKey);
      if (cached == null) {
        AppLogger.debug('Playlist cache: miss (no cache)');
        return null;
      }
      if (cached.isExpired(AppConstants.playlistCacheTtlHours)) {
        AppLogger.debug('Playlist cache: miss (expired)');
        return null;
      }
      AppLogger.info(
        'Playlist cache: hit — ${cached.totalCount} channels, '
        'cached at ${cached.cachedAt}',
      );
      return cached;
    } catch (e) {
      AppLogger.error('Playlist cache read error', e);
      return null;
    }
  }

  /// Returns any cached playlist regardless of expiry (for offline fallback).
  CachedPlaylist? getStaleCache() {
    try {
      return _box.get(_cacheKey);
    } catch (e) {
      AppLogger.error('Stale cache read error', e);
      return null;
    }
  }

  /// Returns true if the checksum matches the cached version (no re-parse needed).
  bool isSameChecksum(String checksum) {
    final cached = _box.get(_cacheKey);
    return cached?.checksum == checksum;
  }

  Future<void> save({
    required List<Channel> channels,
    required String checksum,
  }) async {
    try {
      final entry = CachedPlaylist(
        channels: channels,
        cachedAt: DateTime.now(),
        checksum: checksum,
        totalCount: channels.length,
      );
      await _box.put(_cacheKey, entry);
      AppLogger.info('Playlist cached: ${channels.length} channels');
    } catch (e, st) {
      throw StorageException(
        message: 'Failed to cache playlist: $e',
        stackTrace: st,
      );
    }
  }

  Future<void> clear() async {
    await _box.delete(_cacheKey);
    AppLogger.info('Playlist cache cleared');
  }
}
