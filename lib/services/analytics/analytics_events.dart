abstract class AnalyticsEvent {
  const AnalyticsEvent();
  String get name;
  Map<String, Object>? get parameters => null;
}

class ChannelViewEvent extends AnalyticsEvent {
  const ChannelViewEvent({
    required this.channelId,
    required this.channelName,
    required this.category,
  });

  final String channelId;
  final String channelName;
  final String category;

  @override
  String get name => 'channel_view';

  @override
  Map<String, Object> get parameters => {
        'channel_id': channelId,
        'channel_name': channelName,
        'category': category,
      };
}

class FavoriteAddedEvent extends AnalyticsEvent {
  const FavoriteAddedEvent({required this.channelId, required this.channelName});

  final String channelId;
  final String channelName;

  @override
  String get name => 'favorite_added';

  @override
  Map<String, Object> get parameters => {
        'channel_id': channelId,
        'channel_name': channelName,
      };
}

class FavoriteRemovedEvent extends AnalyticsEvent {
  const FavoriteRemovedEvent({required this.channelId});
  final String channelId;

  @override
  String get name => 'favorite_removed';

  @override
  Map<String, Object> get parameters => {'channel_id': channelId};
}

class PlaylistRefreshedEvent extends AnalyticsEvent {
  const PlaylistRefreshedEvent({required this.channelCount});
  final int channelCount;

  @override
  String get name => 'playlist_refreshed';

  @override
  Map<String, Object> get parameters => {'channel_count': channelCount};
}

class PlayerErrorEvent extends AnalyticsEvent {
  const PlayerErrorEvent({
    required this.channelId,
    required this.errorCode,
    required this.attempt,
  });

  final String channelId;
  final String errorCode;
  final int attempt;

  @override
  String get name => 'player_error';

  @override
  Map<String, Object> get parameters => {
        'channel_id': channelId,
        'error_code': errorCode,
        'attempt': attempt,
      };
}
