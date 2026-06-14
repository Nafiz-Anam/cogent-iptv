class AppConstants {
  AppConstants._();

  static const String appVersion = '1.0.0';

  // Hive box names
  static const String boxPlaylistCache = 'playlist_cache';
  static const String boxFavorites = 'favorites';
  static const String boxWatchHistory = 'watch_history';
  static const String boxAppSettings = 'app_settings';

  // Hive type IDs
  static const int hiveTypeChannel = 0;
  static const int hiveTypeWatchHistory = 1;
  static const int hiveTypeFavorite = 2;
  static const int hiveTypeCachedPlaylist = 3;

  // Cache
  static const int playlistCacheTtlHours = 6;
  static const int maxWatchHistoryEntries = 50;
  static const int watchHistoryRetentionDays = 30;

  // Player
  static const int playerRetryMaxAttempts = 3;
  static const Duration playerRetryBaseDelay = Duration(seconds: 1);
  static const Duration playerControlsAutoHide = Duration(seconds: 4);

  // Search
  static const Duration searchDebounce = Duration(milliseconds: 300);

  // TV
  static const Duration tvOverlayAutoHide = Duration(seconds: 5);

  // Network
  static const Duration httpConnectTimeout = Duration(seconds: 15);
  static const Duration httpReceiveTimeout = Duration(seconds: 30);
}
