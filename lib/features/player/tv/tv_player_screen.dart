import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../../core/constants/app_constants.dart';
import '../../../models/channel.dart';
import '../../../services/player/player_state.dart';
import '../../favorites/favorites_provider.dart';
import '../player_provider.dart';
import 'widgets/tv_player_overlay.dart';

class TvPlayerScreen extends ConsumerStatefulWidget {
  const TvPlayerScreen({required this.channel, super.key});

  final Channel channel;

  @override
  ConsumerState<TvPlayerScreen> createState() => _TvPlayerScreenState();
}

class _TvPlayerScreenState extends ConsumerState<TvPlayerScreen> {
  late final VideoController _videoController;
  Timer? _overlayTimer;
  bool _overlayVisible = true;
  bool _controllerReady = false;

  @override
  void initState() {
    super.initState();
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
        _scheduleOverlayHide();
      }
    });
  }

  Future<void> _exitPlayer() async {
    _overlayTimer?.cancel();
    // Await full stop so mpv releases native callbacks before Dart GC runs
    await ref.read(playerProvider.notifier).stop();
    // Give mpv's native thread time to finish any in-flight callbacks
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) context.pop();
  }

  @override
  void dispose() {
    _overlayTimer?.cancel();
    // Do NOT call ref.read() here — Riverpod forbids ref use in dispose().
    // Player is stopped in _exitPlayer() before pop.
    super.dispose();
  }

  void _toggleOverlay() {
    setState(() => _overlayVisible = !_overlayVisible);
    if (_overlayVisible) _scheduleOverlayHide();
  }

  void _showOverlay() {
    setState(() => _overlayVisible = true);
    _scheduleOverlayHide();
  }

  void _scheduleOverlayHide() {
    _overlayTimer?.cancel();
    _overlayTimer = Timer(AppConstants.tvOverlayAutoHide, () {
      if (mounted) setState(() => _overlayVisible = false);
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final notifier = ref.read(playerProvider.notifier);

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        notifier.nextChannel();
        _showOverlay();
        return KeyEventResult.handled;

      case LogicalKeyboardKey.arrowDown:
        notifier.previousChannel();
        _showOverlay();
        return KeyEventResult.handled;

      case LogicalKeyboardKey.select:
      case LogicalKeyboardKey.enter:
        _toggleOverlay();
        return KeyEventResult.handled;

      case LogicalKeyboardKey.goBack:
      case LogicalKeyboardKey.escape:
        _exitPlayer();
        return KeyEventResult.handled;

      default:
        _showOverlay();
        return KeyEventResult.ignored;
    }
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
      body: Focus(
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video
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

            // Buffering
            playerAsync.when(
              data: (state) => (state.isLoading || state.isBuffering)
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    )
                  : const SizedBox.shrink(),
              loading: () =>
                  const Center(child: CircularProgressIndicator(color: Colors.white)),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // Error state
            playerAsync.when(
              data: (state) => state.hasError
                  ? _TvErrorOverlay(
                      message: state.errorMessage ?? 'Playback error',
                      onRetry: () =>
                          ref.read(playerProvider.notifier).retryCurrentChannel(),
                      onBack: () {
                        ref.read(playerProvider.notifier).stop();
                        context.pop();
                      },
                    )
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),

            // Overlay
            AnimatedOpacity(
              opacity: _overlayVisible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 250),
              child: IgnorePointer(
                ignoring: !_overlayVisible,
                child: playerAsync.when(
                  data: (state) => TvPlayerOverlay(
                    channel: state.currentChannel ?? widget.channel,
                    playerState: state,
                    isFavorite: ref.watch(
                      isFavoriteProvider(
                        state.currentChannel?.id ?? widget.channel.id,
                      ),
                    ),
                    onFavoriteToggle: () => ref
                        .read(favoritesProvider.notifier)
                        .toggle(state.currentChannel ?? widget.channel),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        ),
      ),
      ), // Scaffold
    ); // PopScope
  }
}

class _TvErrorOverlay extends StatelessWidget {
  const _TvErrorOverlay({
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
            const Icon(Icons.error_outline, color: Colors.white, size: 80),
            const SizedBox(height: 24),
            Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 20),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Press OK to retry • Press BACK to exit',
              style: TextStyle(color: Colors.white54, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
