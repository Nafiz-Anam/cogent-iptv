/// Extracts individual attribute values from an EXTINF line.
/// Handles both quoted and unquoted values, and comma-terminated display name.
class M3uTagExtractor {
  M3uTagExtractor(this.extinf);

  final String extinf;

  String extract(String tag) {
    // Match: tag="value" or tag=value (no quotes)
    final quotedPattern = RegExp('$tag="([^"]*)"', caseSensitive: false);
    final quotedMatch = quotedPattern.firstMatch(extinf);
    if (quotedMatch != null) return quotedMatch.group(1) ?? '';

    final unquotedPattern = RegExp('$tag=([^\\s,]+)', caseSensitive: false);
    final unquotedMatch = unquotedPattern.firstMatch(extinf);
    return unquotedMatch?.group(1) ?? '';
  }

  /// The display name is the part after the last comma on the EXTINF line.
  String get displayName {
    final commaIndex = extinf.lastIndexOf(',');
    if (commaIndex == -1 || commaIndex == extinf.length - 1) return '';
    return extinf.substring(commaIndex + 1).trim();
  }
}
