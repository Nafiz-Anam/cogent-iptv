import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../models/channel.dart';
import '../../../services/player/player_state.dart';
import '../../favorites/favorites_provider.dart';
import '../player_provider.dart';
import 'widgets/channel_info_overlay.dart';
import 'widgets/player_controls.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({required this.channel, super.key});

  final Channel channel;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late final VideoController _videoController;
  bool _controllerReady = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Create VideoController first, then play — order matters for frame capture
    final playerService = ref.read(mediaPlayerProvider);
    _videoController = VideoController(
      playerService.player,
      configuration: const VideoControllerConfiguration(
        enableHardwareAcceleration: true,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _controllerReady = true);
        ref.read(playerProvider.notifier).play(widget.channel);
      }
    });
  }

  Future<void> _exitPlayer() async {
    await ref.read(playerProvider.notifier).stop();
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) context.pop();
  }

  @override
  void dispose() {
    // Do NOT call ref.read() here — use _exitPlayer() for clean exit instead
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playerAsync = ref.watch(playerProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exitPlayer();
      },
      child: Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => ref.read(playerProvider.notifier).showControls(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video output
            if (_controllerReady)
              playerAsync.when(
                data: (state) => state.isActive
                    ? Video(controller: _videoController)
                    : const ColoredBox(color: Colors.black),
                loading: () => const ColoredBox(color: Colors.black),
                error: (_, __) => const ColoredBox(color: Colors.black),
              )
            else
              const ColoredBox(color: Colors.black),

            // Buffering indicator
            playerAsync.when(
              data: (state) => state.isBuffering || state.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : const SizedBox.shrink(),
              loading: () => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // Error state
            playerAsync.when(
              data: (state) => state.hasError
                  ? _ErrorOverlay(
                      message: state.errorMessage ?? 'Playback error',
                      onRetry: () =>
                          ref.read(playerProvider.notifier).retryCurrentChannel(),
                      onBack: _exitPlayer,
                    )
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // Controls overlay
            playerAsync.when(
              data: (state) => AnimatedOpacity(
                opacity: state.isControlsVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Column(
                  children: [
                    ChannelInfoOverlay(
                      channel: state.currentChannel ?? widget.channel,
                      onBack: _exitPlayer,
                    ),
                    const Spacer(),
                    PlayerControls(
                      playerState: state,
                      onPrevious: () =>
                          ref.read(playerProvider.notifier).previousChannel(),
                      onNext: () =>
                          ref.read(playerProvider.notifier).nextChannel(),
                      onFavoriteToggle: () => ref
                          .read(favoritesProvider.notifier)
                          .toggle(state.currentChannel ?? widget.channel),
                      isFavorite: ref.watch(
                        isFavoriteProvider(
                          state.currentChannel?.id ?? widget.channel.id,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
      ), // Scaffold
    ); // PopScope
  }
}

class _ErrorOverlay extends StatelessWidget {
  const _ErrorOverlay({
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                  ),
                  child: const Text('Go Back'),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
