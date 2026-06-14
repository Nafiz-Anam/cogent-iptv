sealed class PlayerEvent {
  const PlayerEvent();
}

class PlayEvent extends PlayerEvent {
  const PlayEvent(this.streamUrl);
  final String streamUrl;
}

class StopEvent extends PlayerEvent {
  const StopEvent();
}

class ErrorEvent extends PlayerEvent {
  const ErrorEvent(this.message);
  final String message;
}

class BufferingEvent extends PlayerEvent {
  const BufferingEvent(this.isBuffering);
  final bool isBuffering;
}
