import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/logger.dart';
import '../../models/channel.dart';
import '../../repositories/history_repository.dart';
import '../../services/analytics/analytics_service.dart';
import '../../services/player/media_player_service.dart';
import '../../services/player/player_state.dart';
import '../splash/splash_provider.dart';

final _historyRepoProvider = Provider<HistoryRepository>(
  (_) => HistoryRepository(),
);

final mediaPlayerProvider = Provider<MediaPlayerService>((ref) {
  final player = MediaPlayerService();
  ref.onDispose(() => player.dispose());
  return player;
});

class PlayerNotifier extends AsyncNotifier<PlayerState> {
  MediaPlayerService get _mediaPlayer => ref.read(mediaPlayerProvider);
  HistoryRepository get _historyRepo => ref.read(_historyRepoProvider);

  StreamSubscription? _bufferingSub;
  StreamSubscription? _errorSub;
  Timer? _controlsTimer;
  Timer? _retryTimer;
  int _retryCount = 0;
  Channel? _pendingChannel;

  @override
  Future<PlayerState> build() async {
    ref.onDispose(_cleanup);
    _setupPlayerListeners();
    return const PlayerState.idle();
  }

  void _setupPlayerListeners() {
    _bufferingSub = _mediaPlayer.onBuffering.listen((buffering) {
      final current = state.valueOrNull;
      if (current == null) return;
      if (buffering) {
        state = AsyncData(
          current.copyWith(status: PlayerStatus.buffering),
        );
      } else if (current.status == PlayerStatus.buffering) {
        state = AsyncData(
          current.copyWith(status: PlayerStatus.playing),
        );
      }
    });

    _errorSub = _mediaPlayer.onError.listen((error) {
      _handlePlayerError(error);
    });
  }

  Future<void> play(Channel channel) async {
    _retryCount = 0;
    _pendingChannel = channel;
    await _doPlay(channel);
  }

  Future<void> _doPlay(Channel channel) async {
    state = AsyncData(
      PlayerState(
        status: PlayerStatus.loading,
        currentChannel: channel,
        isControlsVisible: true,
      ),
    );

    try {
      await _mediaPlayer.play(channel);
      state = AsyncData(
        PlayerState(
          status: PlayerStatus.playing,
          currentChannel: channel,
          isControlsVisible: true,
        ),
      );

      // Record in history
      await _historyRepo.record(channel);
      await AnalyticsService.instance.logChannelView(
        channelId: channel.id,
        channelName: channel.displayName,
        category: channel.groupTitle,
      );

      _scheduleControlsHide();
    } catch (e) {
      _handlePlayerError(e.toString());
    }
  }

  void _handlePlayerError(String error) {
    final current = state.valueOrNull;
    if (current == null) return;

    AppLogger.error('Player error (attempt ${_retryCount + 1})', error);

    if (_retryCount < AppConstants.playerRetryMaxAttempts) {
      _retryCount++;
      final delay = AppConstants.playerRetryBaseDelay * _retryCount;
      AppLogger.info('Retrying in ${delay.inSeconds}s...');

      state = AsyncData(
        current.copyWith(
          status: PlayerStatus.buffering,
          retryCount: _retryCount,
        ),
      );

      _retryTimer?.cancel();
      _retryTimer = Timer(delay, () {
        if (_pendingChannel != null) {
          try {
            _doPlay(_pendingChannel!);
          } catch (_) {}
        }
      });
    } else {
      state = AsyncData(
        current.copyWith(
          status: PlayerStatus.error,
          errorMessage: 'Stream unavailable. Please try another channel.',
          retryCount: _retryCount,
        ),
      );
    }
  }

  Future<void> stop() async {
    _controlsTimer?.cancel();
    _retryTimer?.cancel();
    _retryCount = 0;
    _pendingChannel = null;
    try {
      // Fully await stop so mpv native thread finishes before Dart GC
      await _mediaPlayer.stop();
    } catch (_) {}
    try {
      state = const AsyncData(PlayerState.idle());
    } catch (_) {}
  }

  Future<void> nextChannel() async {
    final channels = ref.read(channelsProvider).valueOrNull;
    final current = state.valueOrNull?.currentChannel;
    if (channels == null || current == null) return;

    final idx = channels.indexWhere((c) => c.id == current.id);
    if (idx == -1 || idx >= channels.length - 1) return;
    await play(channels[idx + 1]);
  }

  Future<void> previousChannel() async {
    final channels = ref.read(channelsProvider).valueOrNull;
    final current = state.valueOrNull?.currentChannel;
    if (channels == null || current == null) return;

    final idx = channels.indexWhere((c) => c.id == current.id);
    if (idx <= 0) return;
    await play(channels[idx - 1]);
  }

  void showControls() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(isControlsVisible: true));
    _scheduleControlsHide();
  }

  void hideControls() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(isControlsVisible: false));
  }

  void _scheduleControlsHide() {
    _controlsTimer?.cancel();
    _controlsTimer = Timer(AppConstants.playerControlsAutoHide, hideControls);
  }

  void retryCurrentChannel() {
    _retryCount = 0;
    if (_pendingChannel != null) _doPlay(_pendingChannel!);
  }

  void _cleanup() {
    _bufferingSub?.cancel();
    _errorSub?.cancel();
    _controlsTimer?.cancel();
    _retryTimer?.cancel();
  }
}

final playerProvider =
    AsyncNotifierProvider<PlayerNotifier, PlayerState>(PlayerNotifier.new);
