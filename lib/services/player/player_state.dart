import '../../models/channel.dart';

enum PlayerStatus { idle, loading, playing, buffering, error }

class PlayerState {
  const PlayerState({
    required this.status,
    this.currentChannel,
    this.errorMessage,
    this.retryCount = 0,
    this.position = Duration.zero,
    this.isControlsVisible = true,
  });

  const PlayerState.idle()
      : status = PlayerStatus.idle,
        currentChannel = null,
        errorMessage = null,
        retryCount = 0,
        position = Duration.zero,
        isControlsVisible = true;

  final PlayerStatus status;
  final Channel? currentChannel;
  final String? errorMessage;
  final int retryCount;
  final Duration position;
  final bool isControlsVisible;

  bool get isPlaying => status == PlayerStatus.playing;
  bool get isLoading => status == PlayerStatus.loading;
  bool get isBuffering => status == PlayerStatus.buffering;
  bool get hasError => status == PlayerStatus.error;
  bool get isActive => currentChannel != null;

  PlayerState copyWith({
    PlayerStatus? status,
    Channel? currentChannel,
    String? errorMessage,
    int? retryCount,
    Duration? position,
    bool? isControlsVisible,
    bool clearChannel = false,
    bool clearError = false,
  }) {
    return PlayerState(
      status: status ?? this.status,
      currentChannel: clearChannel ? null : (currentChannel ?? this.currentChannel),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      retryCount: retryCount ?? this.retryCount,
      position: position ?? this.position,
      isControlsVisible: isControlsVisible ?? this.isControlsVisible,
    );
  }
}
