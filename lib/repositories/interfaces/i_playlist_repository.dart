import '../../models/channel.dart';

abstract interface class IPlaylistRepository {
  /// Loads channels — from cache if fresh, from network otherwise.
  Future<List<Channel>> getChannels({bool forceRefresh = false});

  /// Forces a fresh fetch from the network and updates cache.
  Future<List<Channel>> refreshPlaylist();

  /// Returns cached channels regardless of expiry (for offline use).
  List<Channel>? getCachedChannels();

  /// Whether a non-expired cache exists.
  bool get hasFreshCache;
}
