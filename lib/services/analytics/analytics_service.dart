import '../../core/utils/logger.dart';
import 'analytics_events.dart';

class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  Future<void> initialize() async {
    AppLogger.info('Analytics: disabled (no Firebase config)');
  }

  Future<void> logEvent(AnalyticsEvent event) async {
    AppLogger.debug('Analytics event: ${event.name}', event.parameters);
  }

  Future<void> logChannelView({
    required String channelId,
    required String channelName,
    required String category,
  }) async {
    await logEvent(ChannelViewEvent(
      channelId: channelId,
      channelName: channelName,
      category: category,
    ));
  }

  Future<void> logAppOpen() async {}
  Future<void> logSearch(String query) async {}
  Future<void> setCurrentScreen(String screenName) async {}
}
