import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:uuid/enums.dart';

import '../../models/channel.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/logger.dart';
import 'm3u_tag_extractor.dart';

class M3uParser {
  M3uParser._();
  static final M3uParser instance = M3uParser._();

  static const _uuid = Uuid();

  /// Returns MD5 checksum of the raw M3U content for cache invalidation.
  String checksum(String raw) {
    return md5.convert(utf8.encode(raw)).toString();
  }

  /// Parses raw M3U text into a list of [Channel] objects.
  /// Throws [ParseException] if the content is not a valid M3U playlist.
  List<Channel> parse(String raw) {
    // Strip UTF-8 BOM if present
    final content = raw.startsWith('﻿') ? raw.substring(1) : raw;

    // Normalize line endings
    final lines = content.replaceAll('\r\n', '\n').split('\n');

    if (lines.isEmpty) {
      throw const ParseException(
        message: 'Empty playlist response',
        code: 'EMPTY_RESPONSE',
      );
    }
    // Warn but don't throw — some IPTV providers omit the #EXTM3U header
    if (!lines.first.trim().startsWith('#EXTM3U')) {
      AppLogger.warning('M3U missing #EXTM3U header — attempting parse anyway');
    }

    final channels = <Channel>[];
    String? pendingExtinf;
    int sortOrder = 0;
    int skipped = 0;

    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();

      if (line.isEmpty) continue;

      if (line.startsWith('#EXTINF:')) {
        pendingExtinf = line;
        continue;
      }

      if (line.startsWith('#')) {
        // Other directives — skip
        continue;
      }

      // This line should be a stream URL
      if (!line.startsWith('http') &&
          !line.startsWith('rtsp') &&
          !line.startsWith('rtp') &&
          !line.startsWith('udp') &&
          !line.startsWith('mms')) {
        skipped++;
        pendingExtinf = null;
        continue;
      }

      if (pendingExtinf == null) {
        // Stream URL without preceding EXTINF — create minimal channel
        final channel = Channel(
          id: _uuid.v4(),
          name: 'Channel ${sortOrder + 1}',
          groupTitle: 'Uncategorized',
          tvgId: '',
          tvgName: '',
          logoUrl: '',
          streamUrl: line,
          sortOrder: sortOrder++,
        );
        channels.add(channel);
        continue;
      }

      final extractor = M3uTagExtractor(pendingExtinf);
      final tvgId = extractor.extract('tvg-id');
      final tvgName = extractor.extract('tvg-name');
      final logoUrl = extractor.extract('tvg-logo');
      final groupTitle = extractor.extract('group-title');
      final displayName = extractor.displayName;

      final name = displayName.isNotEmpty
          ? displayName
          : (tvgName.isNotEmpty ? tvgName : 'Channel ${sortOrder + 1}');

      final id = tvgId.isNotEmpty
          ? '${tvgId}_${line.hashCode.abs()}'
          : _uuid.v5(Namespace.url.value, line);

      final channel = Channel(
        id: id,
        name: name,
        groupTitle: _primaryGroup(groupTitle),
        tvgId: tvgId,
        tvgName: tvgName,
        logoUrl: logoUrl,
        streamUrl: line,
        sortOrder: sortOrder++,
      );

      channels.add(channel);
      pendingExtinf = null;
    }

    AppLogger.info(
      'M3U parsed: ${channels.length} channels, $skipped skipped',
    );

    if (channels.isEmpty) {
      throw const ParseException(
        message: 'Playlist contains no valid stream URLs',
        code: 'EMPTY_PLAYLIST',
      );
    }

    return _deduplicateByStreamUrl(channels);
  }

  static String _primaryGroup(String raw) {
    if (raw.isEmpty) return 'Uncategorized';
    final parts = raw.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    return parts.isNotEmpty ? parts.first : 'Uncategorized';
  }

  List<Channel> _deduplicateByStreamUrl(List<Channel> channels) {
    final seen = <String>{};
    final result = <Channel>[];
    for (final channel in channels) {
      final key = channel.streamUrl.toLowerCase();
      if (!seen.contains(key)) {
        seen.add(key);
        result.add(channel);
      }
    }
    final removed = channels.length - result.length;
    if (removed > 0) {
      AppLogger.debug('Deduplication removed $removed duplicate channels');
    }
    return result;
  }
}
