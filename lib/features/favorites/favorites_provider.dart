import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/channel.dart';
import '../../models/favorite_entry.dart';
import '../../repositories/favorites_repository.dart';
import '../../services/analytics/analytics_events.dart';
import '../../services/analytics/analytics_service.dart';

final _favoritesRepoProvider = Provider<FavoritesRepository>(
  (_) => FavoritesRepository(),
);

class FavoritesNotifier extends AsyncNotifier<List<FavoriteEntry>> {
  FavoritesRepository get _repo => ref.read(_favoritesRepoProvider);

  @override
  Future<List<FavoriteEntry>> build() async {
    // Listen to real-time Hive changes
    ref.onDispose(() {});
    return _repo.getAll();
  }

  Future<void> toggle(Channel channel) async {
    final isFav = _repo.isFavorite(channel.id);
    if (isFav) {
      await remove(channel.id);
    } else {
      await add(channel);
    }
  }

  Future<void> add(Channel channel) async {
    await _repo.add(channel);
    state = AsyncData(_repo.getAll());
    AnalyticsService.instance.logEvent(
      FavoriteAddedEvent(
        channelId: channel.id,
        channelName: channel.displayName,
      ),
    );
  }

  Future<void> remove(String channelId) async {
    await _repo.remove(channelId);
    state = AsyncData(_repo.getAll());
    AnalyticsService.instance.logEvent(
      FavoriteRemovedEvent(channelId: channelId),
    );
  }

  bool isFavorite(String channelId) => _repo.isFavorite(channelId);
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<FavoriteEntry>>(
  FavoritesNotifier.new,
);

final isFavoriteProvider = Provider.family<bool, String>((ref, channelId) {
  final repo = ref.watch(_favoritesRepoProvider);
  // Watch favorites to trigger rebuild on changes
  ref.watch(favoritesProvider);
  return repo.isFavorite(channelId);
});
