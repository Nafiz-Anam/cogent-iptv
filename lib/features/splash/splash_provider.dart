import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/connectivity_service.dart';
import '../../repositories/playlist_repository.dart';
import '../../services/cache/playlist_cache_service.dart';
import '../../services/m3u/m3u_parser.dart';
import '../../core/network/dio_client.dart';
import '../../shared/providers/branding_provider.dart';
import '../../models/channel.dart';

enum SplashStatus { loading, ready, error }

class SplashState {
  const SplashState({
    required this.status,
    this.message = '',
    this.errorMessage,
    this.isOffline = false,
  });

  final SplashStatus status;
  final String message;
  final String? errorMessage;
  final bool isOffline;
}

class SplashNotifier extends AsyncNotifier<SplashState> {
  @override
  Future<SplashState> build() async {
    return const SplashState(
      status: SplashStatus.loading,
      message: 'Starting up...',
    );
  }

  Future<void> initialize() async {
    state = const AsyncData(
      SplashState(status: SplashStatus.loading, message: 'Loading channels...'),
    );

    try {
      final branding = ref.read(brandingProvider);
      final repo = PlaylistRepository(
        playlistUrl: branding.playlistUrl,
        dioClient: DioClient.instance,
        cacheService: PlaylistCacheService.instance,
        parser: M3uParser.instance,
        connectivity: ConnectivityService.instance,
      );

      final connectivityStatus =
          await ConnectivityService.instance.currentStatus;
      final isOffline = connectivityStatus == ConnectivityStatus.offline;

      final channels = await repo.getChannels();

      state = AsyncData(
        SplashState(
          status: SplashStatus.ready,
          message: '${channels.length} channels loaded',
          isOffline: isOffline,
        ),
      );
    } catch (e) {
      state = AsyncData(
        SplashState(
          status: SplashStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}

final splashProvider =
    AsyncNotifierProvider<SplashNotifier, SplashState>(SplashNotifier.new);

// Core channels provider — single source of truth for all channel data
final channelsProvider = FutureProvider<List<Channel>>((ref) async {
  final branding = ref.watch(brandingProvider);
  final repo = PlaylistRepository(
    playlistUrl: branding.playlistUrl,
    dioClient: DioClient.instance,
    cacheService: PlaylistCacheService.instance,
    parser: M3uParser.instance,
    connectivity: ConnectivityService.instance,
  );
  return repo.getChannels();
});
