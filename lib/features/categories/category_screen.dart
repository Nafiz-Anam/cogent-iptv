import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/channel.dart';
import '../../routes/route_names.dart';
import '../../shared/widgets/channel_logo.dart';
import '../../shared/widgets/error_view.dart';
import '../../shared/widgets/loading_indicator.dart';
import '../splash/splash_provider.dart';
import 'category_provider.dart';

class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({required this.categoryName, super.key});

  final String categoryName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channelsAsync = ref.watch(channelsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        leading: BackButton(
          color: Colors.white,
          onPressed: () => context.pop(),
        ),
      ),
      body: channelsAsync.when(
        data: (_) {
          final channels =
              ref.watch(filteredChannelsByCategoryProvider(categoryName));
          if (channels.isEmpty) {
            return const ErrorView(
              message: 'No channels in this category',
              icon: Icons.tv_off,
            );
          }
          return _ChannelGrid(
            channels: channels,
            onTap: (ch) => context.push(RouteNames.player, extra: ch),
          );
        },
        loading: () => const LoadingIndicator(message: 'Loading channels...'),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(channelsProvider),
        ),
      ),
    );
  }
}

class _ChannelGrid extends StatelessWidget {
  const _ChannelGrid({required this.channels, required this.onTap});

  final List<Channel> channels;
  final void Function(Channel) onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: channels.length,
      itemBuilder: (context, i) => _ChannelTile(
        channel: channels[i],
        onTap: () => onTap(channels[i]),
      ),
    );
  }
}

class _ChannelTile extends StatelessWidget {
  const _ChannelTile({required this.channel, required this.onTap});

  final Channel channel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.primary.withOpacity(0.1),
                ),
              ),
              child: Center(
                child: ChannelLogo(
                  logoUrl: channel.logoUrl,
                  channelName: channel.displayName,
                  size: 52,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            channel.displayName,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
