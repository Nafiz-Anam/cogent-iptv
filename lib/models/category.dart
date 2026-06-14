import 'channel.dart';

class Category {
  const Category({
    required this.name,
    required this.channels,
    this.iconName,
  });

  final String name;
  final List<Channel> channels;
  final String? iconName;

  int get channelCount => channels.length;

  static const Map<String, String> _iconMap = {
    'sports': 'sports',
    'sport': 'sports',
    'news': 'news',
    'entertainment': 'movie',
    'movies': 'movie',
    'movie': 'movie',
    'kids': 'child_care',
    'children': 'child_care',
    'music': 'music_note',
    'islamic': 'mosque',
    'religious': 'mosque',
    'documentary': 'library_books',
    'general': 'tv',
    'local': 'location_on',
    'international': 'language',
  };

  static String iconForGroup(String groupTitle) {
    final lower = groupTitle.toLowerCase();
    for (final entry in _iconMap.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return 'tv';
  }

  Category copyWith({
    String? name,
    List<Channel>? channels,
    String? iconName,
  }) {
    return Category(
      name: name ?? this.name,
      channels: channels ?? this.channels,
      iconName: iconName ?? this.iconName,
    );
  }
}
