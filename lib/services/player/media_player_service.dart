import 'dart:async';

import 'package:media_kit/media_kit.dart';

import '../../core/utils/logger.dart';
import '../../models/channel.dart';
import 'i_media_player.dart';

class MediaPlayerService implements IMediaPlayer {
  MediaPlayerService() {
    _player = Player(
      configuration: const PlayerConfiguration(
        title: 'StreamLine TV',
        logLevel: MPVLogLevel.warn,
      ),
    );
    _setupStreams();
  }

  late final Player _player;
  Player get player => _player;

  final _bufferingController = StreamController<bool>.broadcast();
  final _errorController = StreamController<String>.broadcast();
  final _positionController = StreamController<Duration>.broadcast();

  StreamSubscription? _bufferingSub;
  StreamSubscription? _errorSub;
  StreamSubscription? _positionSub;

  void _setupStreams() {
    _bufferingSub = _player.stream.buffering.listen((buffering) {
      _bufferingController.add(buffering);
    });

    _errorSub = _player.stream.error.listen((error) {
      AppLogger.error('MediaKit error', error);
      _errorController.add(error);
    });

    _positionSub = _player.stream.position.listen((position) {
      _positionController.add(position);
    });
  }

  @override
  Future<void> play(Channel channel) async {
    AppLogger.info('MediaKit: opening ${channel.streamUrl}');
    await _player.open(
      Media(channel.streamUrl),
      play: true,
    );
  }

  @override
  Future<void> stop() async {
    await _player.stop();
  }

  @override
  Future<void> dispose() async {
    await _bufferingSub?.cancel();
    await _errorSub?.cancel();
    await _positionSub?.cancel();
    await _bufferingController.close();
    await _errorController.close();
    await _positionController.close();
    await _player.dispose();
  }

  @override
  Stream<bool> get onBuffering => _bufferingController.stream;

  @override
  Stream<String> get onError => _errorController.stream;

  @override
  Stream<Duration> get onPositionChanged => _positionController.stream;
}
