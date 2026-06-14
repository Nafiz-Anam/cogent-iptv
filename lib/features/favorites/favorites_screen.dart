import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/channel.dart';
import '../../routes/route_names.dart';
import '../../shared/widgets/channel_logo.dart';
import '../../shared/widgets/error_view.dart';
import 'favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        leading: BackButton(
          color: Colors.white,
          onPressed: () => context.pop(),
        ),
      ),
      body: favoritesAsync.when(
        data: (favorites) {
          if (favorites.isEmpty) {
            return const ErrorView(
              message: 'No favorites yet.\nTap the heart icon while watching to add.',
              icon: Icons.favorite_border,
            );
          }
          return ListView.builder(
            itemCount: favorites.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, i) {
              final fav = favorites[i];
              final channel = Channel(
                id: fav.channelId,
                name: fav.channelName,
                groupTitle: fav.groupTitle,
                tvgId: '',
                tvgName: fav.channelName,
                logoUrl: fav.logoUrl,
                streamUrl: fav.streamUrl,
                sortOrder: i,
              );
              return ListTile(
                leading: ChannelLogo(
                  logoUrl: fav.logoUrl,
                  channelName: fav.channelName,
                  size: 44,
                ),
                title: Text(fav.channelName),
                subtitle: Text(fav.groupTitle),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () =>
                          ref.read(favoritesProvider.notifier).remove(fav.channelId),
                    ),
                    const Icon(Icons.play_circle_outline),
                  ],
                ),
                onTap: () => context.push(RouteNames.player, extra: channel),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(message: e.toString()),
      ),
    );
  }
}
