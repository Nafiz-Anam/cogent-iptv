import '../core/errors/app_exception.dart';
import '../core/network/connectivity_service.dart';
import '../core/network/dio_client.dart';
import '../core/utils/logger.dart';
import '../models/channel.dart';
import '../services/cache/playlist_cache_service.dart';
import '../services/json_playlist/json_playlist_parser.dart';
import '../services/m3u/m3u_parser.dart';
import 'interfaces/i_playlist_repository.dart';

/// Supports both M3U playlists and Cogent-style JSON playlists.
/// Format is auto-detected from the response content — no config needed.
class PlaylistRepository implements IPlaylistRepository {
  PlaylistRepository({
    required this.playlistUrl,
    required DioClient dioClient,
    required PlaylistCacheService cacheService,
    required M3uParser parser,
    required ConnectivityService connectivity,
  })  : _dioClient = dioClient,
        _cacheService = cacheService,
        _m3uParser = parser,
        _jsonParser = JsonPlaylistParser.instance,
        _connectivity = connectivity;

  final String playlistUrl;
  final DioClient _dioClient;
  final PlaylistCacheService _cacheService;
  final M3uParser _m3uParser;
  final JsonPlaylistParser _jsonParser;
  final ConnectivityService _connectivity;

  /// Derives base URL for resolving relative logo/asset paths in JSON playlists.
  String get _baseUrl {
    final uri = Uri.parse(playlistUrl);
    final port = uri.port;
    final hasDefaultPort =
        (uri.scheme == 'http' && port == 80) ||
        (uri.scheme == 'https' && port == 443) ||
        port == -1;
    final portStr = hasDefaultPort ? '' : ':$port';
    return '${uri.scheme}://${uri.host}$portStr';
  }

  @override
  bool get hasFreshCache => _cacheService.getValidCache() != null;

  @override
  List<Channel>? getCachedChannels() =>
      _cacheService.getStaleCache()?.channels;

  @override
  Future<List<Channel>> getChannels({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = _cacheService.getValidCache();
      if (cached != null) {
        AppLogger.info('Serving ${cached.totalCount} channels from cache');
        _backgroundRefreshIfNeeded();
        return cached.channels;
      }
    }

    final status = await _connectivity.currentStatus;
    if (status == ConnectivityStatus.offline) {
      final stale = _cacheService.getStaleCache();
      if (stale != null) {
        AppLogger.warning('Offline — serving stale cache (${stale.totalCount} channels)');
        return stale.channels;
      }
      throw const NetworkException(
        message: 'No internet connection and no cached playlist available',
        code: 'OFFLINE_NO_CACHE',
      );
    }

    return _fetchAndCache();
  }

  @override
  Future<List<Channel>> refreshPlaylist() async {
    final status = await _connectivity.currentStatus;
    if (status == ConnectivityStatus.offline) {
      throw const NetworkException(
        message: 'Cannot refresh: no internet connection',
        code: 'OFFLINE',
      );
    }
    return _fetchAndCache();
  }

  Future<List<Channel>> _fetchAndCache() async {
    final url = _effectiveUrl(playlistUrl);
    AppLogger.info('Fetching playlist from $url');

    final raw = await _dioClient.downloadText(url);
    final checksum = _m3uParser.checksum(raw);

    if (_cacheService.isSameChecksum(checksum)) {
      AppLogger.info('Playlist unchanged (checksum match) — extending cache TTL');
      final existing = _cacheService.getStaleCache()!;
      await _cacheService.save(channels: existing.channels, checksum: checksum);
      return existing.channels;
    }

    final channels = _parseAuto(raw, sourceUrl: url);
    await _cacheService.save(channels: channels, checksum: checksum);
    return channels;
  }

  /// Auto-detects format from response content and parses accordingly.
  /// Supports:
  ///   - Standard M3U  (#EXTM3U header)
  ///   - Cogent-style JSON  ({ "channels": [...] })
  ///   - JSON array  ([ {...}, ... ])
  List<Channel> _parseAuto(String raw, {required String sourceUrl}) {
    final trimmed = raw.trimLeft();

    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      AppLogger.info('Format detected: JSON playlist');
      return _jsonParser.parse(raw, baseUrl: _baseUrl);
    }

    if (trimmed.startsWith('#EXTM3U') || trimmed.startsWith('#EXT')) {
      AppLogger.info('Format detected: M3U playlist');
      return _m3uParser.parse(raw);
    }

    // Last resort — try M3U anyway (some servers omit the header)
    AppLogger.warning('Unknown format — attempting M3U parse');
    return _m3uParser.parse(raw);
  }

  /// If the URL points to a bare host root, try the known JSON endpoint.
  /// This keeps M3U URLs working unchanged.
  String _effectiveUrl(String url) {
    final uri = Uri.parse(url);
    if (uri.path.isEmpty || uri.path == '/') {
      final jsonUrl = url.trimRight().endsWith('/')
          ? '${url.trimRight()}tv_channels.json'
          : '$url/tv_channels.json';
      AppLogger.info('Root URL detected — resolving to $jsonUrl');
      return jsonUrl;
    }
    return url;
  }

  void _backgroundRefreshIfNeeded() {
    Future.microtask(() async {
      try {
        final status = await _connectivity.currentStatus;
        if (status == ConnectivityStatus.online) {
          await _fetchAndCache();
          AppLogger.info('Background playlist refresh complete');
        }
      } catch (e) {
        AppLogger.debug('Background refresh skipped', e);
      }
    });
  }
}
