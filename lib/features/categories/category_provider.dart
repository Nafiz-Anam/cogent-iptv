import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/category.dart';
import '../../models/channel.dart';
import '../splash/splash_provider.dart';

final categoriesProvider = Provider<List<Category>>((ref) {
  final channelsAsync = ref.watch(channelsProvider);
  return channelsAsync.maybeWhen(
    data: (channels) => _buildCategories(channels),
    orElse: () => [],
  );
});

final categoryByNameProvider =
    Provider.family<Category?, String>((ref, name) {
  final categories = ref.watch(categoriesProvider);
  return categories.firstWhereOrNull((c) => c.name == name);
});

List<Category> _buildCategories(List<Channel> channels) {
  final groupMap = <String, List<Channel>>{};
  for (final channel in channels) {
    groupMap.putIfAbsent(channel.groupTitle, () => []).add(channel);
  }

  return groupMap.entries.map((e) {
    return Category(
      name: e.key,
      channels: e.value,
      iconName: Category.iconForGroup(e.key),
    );
  }).toList()
    ..sort((a, b) => a.name.compareTo(b.name));
}

final filteredChannelsByCategoryProvider =
    Provider.family<List<Channel>, String>((ref, categoryName) {
  final category = ref.watch(categoryByNameProvider(categoryName));
  return category?.channels ?? [];
});
