import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/channel.dart';
import '../splash/splash_provider.dart';

final searchQueryProvider = StateProvider<String>((_) => '');

final searchResultsProvider = Provider<List<Channel>>((ref) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  if (query.isEmpty) return [];

  final channelsAsync = ref.watch(channelsProvider);
  return channelsAsync.maybeWhen(
    data: (channels) => channels
        .where(
          (c) =>
              c.displayName.toLowerCase().contains(query) ||
              c.groupTitle.toLowerCase().contains(query) ||
              c.tvgId.toLowerCase().contains(query),
        )
        .toList(),
    orElse: () => [],
  );
});
