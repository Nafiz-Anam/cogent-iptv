import '../../models/channel.dart';

abstract interface class IMediaPlayer {
  Future<void> play(Channel channel);
  Future<void> stop();
  Future<void> dispose();
  Stream<bool> get onBuffering;
  Stream<String> get onError;
  Stream<Duration> get onPositionChanged;
}
