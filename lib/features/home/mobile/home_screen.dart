import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/categories/category_provider.dart';
import '../../../features/favorites/favorites_provider.dart';
import '../../../features/splash/splash_provider.dart';
import '../../../models/channel.dart';
import '../../../models/favorite_entry.dart';
import '../../../repositories/history_repository.dart';
import '../../../routes/route_names.dart';
import '../../../shared/providers/branding_provider.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/offline_banner.dart';
import 'widgets/category_rail.dart';
import 'widgets/channel_card.dart';
import 'widgets/section_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branding = ref.watch(brandingProvider);
    final channelsAsync = ref.watch(channelsProvider);
    final categories = ref.watch(categoriesProvider);
    final favoritesAsync = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                // App bar
                SliverAppBar(
                  floating: true,
                  snap: true,
                  elevation: 0,
                  backgroundColor: const Color(0xFF1A3A6B),
                  shadowColor: Colors.transparent,
                  title: Text(
                    branding.appName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      letterSpacing: -0.2,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.search, color: Colors.white),
                      onPressed: () => context.push(RouteNames.search),
                    ),
                    IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.white),
                      onPressed: () => context.push(RouteNames.favorites),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: () => ref.invalidate(channelsProvider),
                    ),
                    IconButton(
                      icon: const Icon(Icons.headset_mic_rounded, color: Colors.white),
                      tooltip: 'Support',
                      onPressed: () => context.push(RouteNames.support),
                    ),
                  ],
                ),

                // Categories rail
                if (categories.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionHeader(title: 'Browse'),
                        CategoryRail(
                          categories: categories,
                          onCategoryTap: (cat) =>
                              context.push(RouteNames.category, extra: cat.name),
                        ),
                      ],
                    ),
                  ),

                // Continue Watching
                SliverToBoxAdapter(
                  child: _ContinueWatchingSection(
                    onChannelTap: (ch) =>
                        context.push(RouteNames.player, extra: ch),
                  ),
                ),

                // Favorites section
                favoritesAsync.when(
                  data: (favs) => favs.isEmpty
                      ? const SliverToBoxAdapter(child: SizedBox.shrink())
                      : SliverToBoxAdapter(
                          child: _FavoritesSection(
                            favorites: favs,
                            onChannelTap: (ch) =>
                                context.push(RouteNames.player, extra: ch),
                          ),
                        ),
                  loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
                  error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
                ),

                // All channels by category
                channelsAsync.when(
                  data: (_) => SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final cat = categories[i];
                        return _CategoryRow(
                          category: cat.name,
                          channels: cat.channels.take(15).toList(),
                          onChannelTap: (ch) =>
                              context.push(RouteNames.player, extra: ch),
                          onSeeAll: () =>
                              context.push(RouteNames.category, extra: cat.name),
                        );
                      },
                      childCount: categories.length,
                    ),
                  ),
                  loading: () => const SliverFillRemaining(
                    child: LoadingIndicator(message: 'Loading channels...'),
                  ),
                  error: (e, _) => SliverFillRemaining(
                    child: ErrorView(
                      message: 'Could not load channels.\nPlease check your connection.',
                      onRetry: () => ref.invalidate(channelsProvider),
                    ),
                  ),
                ),

                const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueWatchingSection extends StatelessWidget {
  const _ContinueWatchingSection({required this.onChannelTap});
  final void Function(Channel) onChannelTap;

  @override
  Widget build(BuildContext context) {
    final repo = HistoryRepository();
    final recent = repo.getRecent(limit: 10);
    if (recent.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Continue Watching'),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: recent.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final entry = recent[i];
              final channel = Channel(
                id: entry.channelId,
                name: entry.channelName,
                groupTitle: entry.groupTitle,
                tvgId: '',
                tvgName: entry.channelName,
                logoUrl: entry.logoUrl,
                streamUrl: entry.streamUrl,
                sortOrder: i,
              );
              return ChannelCard(
                channel: channel,
                onTap: () => onChannelTap(channel),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FavoritesSection extends StatelessWidget {
  const _FavoritesSection({
    required this.favorites,
    required this.onChannelTap,
  });

  final List<FavoriteEntry> favorites;
  final void Function(Channel) onChannelTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Favorites'),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: favorites.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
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
              return ChannelCard(
                channel: channel,
                onTap: () => onChannelTap(channel),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.channels,
    required this.onChannelTap,
    required this.onSeeAll,
  });

  final String category;
  final List<Channel> channels;
  final void Function(Channel) onChannelTap;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (channels.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: category, onSeeAll: onSeeAll),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: channels.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => ChannelCard(
              channel: channels[i],
              onTap: () => onChannelTap(channels[i]),
            ),
          ),
        ),
      ],
    );
  }
}
