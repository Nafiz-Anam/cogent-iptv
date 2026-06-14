import 'dart:convert';

import '../../core/errors/app_exception.dart';
import '../../core/utils/logger.dart';
import '../../models/channel.dart';

class JsonPlaylistParser {
  JsonPlaylistParser._();
  static final JsonPlaylistParser instance = JsonPlaylistParser._();

  /// Parses the Cogent Broadband tv_channels.json format into [Channel] objects.
  /// Logo paths are relative (e.g. "img/channels/foo.png") — pass [baseUrl] to resolve them.
  List<Channel> parse(String rawJson, {required String baseUrl}) {
    late final Map<String, dynamic> data;
    try {
      data = json.decode(rawJson) as Map<String, dynamic>;
    } catch (e) {
      throw ParseException(
        message: 'Invalid JSON: $e',
        code: 'INVALID_JSON',
      );
    }

    final rawChannels = data['channels'] as List<dynamic>?;
    if (rawChannels == null || rawChannels.isEmpty) {
      throw const ParseException(
        message: 'No channels found in JSON response',
        code: 'EMPTY_PLAYLIST',
      );
    }

    final channels = <Channel>[];
    int sortOrder = 0;

    for (final item in rawChannels) {
      try {
        final map = item as Map<String, dynamic>;

        // Skip hidden channels
        final status = (map['status'] as String? ?? 'visible').toLowerCase();
        if (status == 'hidden') continue;

        final name = (map['name'] as String? ?? '').trim();
        final category = (map['category'] as String? ?? 'Uncategorized').trim();
        final streamUrl = (map['url'] as String? ?? '').trim();
        final logoPath = (map['logo'] as String? ?? '').trim();

        if (streamUrl.isEmpty) continue;

        // Resolve relative logo URLs
        final logoUrl = logoPath.isNotEmpty
            ? (logoPath.startsWith('http') ? logoPath : '$baseUrl/$logoPath')
            : '';

        final id = '${category}_${name}_${sortOrder}'.replaceAll(' ', '_');

        channels.add(Channel(
          id: id,
          name: name,
          groupTitle: category,
          tvgId: '',
          tvgName: name,
          logoUrl: logoUrl,
          streamUrl: streamUrl,
          sortOrder: sortOrder++,
        ));
      } catch (e) {
        AppLogger.warning('Skipping malformed channel entry', e);
      }
    }

    AppLogger.info('JSON playlist parsed: ${channels.length} channels');
    return channels;
  }
}
