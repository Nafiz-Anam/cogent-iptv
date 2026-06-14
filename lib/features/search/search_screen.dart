import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/debouncer.dart';
import '../../routes/route_names.dart';
import '../../shared/widgets/channel_logo.dart';
import 'search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _debouncer = Debouncer(duration: AppConstants.searchDebounce);

  @override
  void dispose() {
    _controller.dispose();
    _debouncer.dispose();
    // Clear search query without using ref (already disposed at this point)
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.primary,
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          cursorColor: Colors.white,
          decoration: InputDecoration(
            hintText: 'Search channels...',
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            fillColor: Colors.transparent,
          ),
          onChanged: (query) {
            _debouncer.run(() {
              ref.read(searchQueryProvider.notifier).state = query;
            });
          },
        ),
        leading: BackButton(
          color: Colors.white,
          onPressed: () => context.pop(),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.white),
              onPressed: () {
                _controller.clear();
                ref.read(searchQueryProvider.notifier).state = '';
              },
            ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final query = ref.watch(searchQueryProvider);

          if (query.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search,
                    size: 80,
                    color: colors.primary.withOpacity(0.2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Search for channels',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colors.onSurface.withOpacity(0.5),
                        ),
                  ),
                ],
              ),
            );
          }

          if (results.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tv_off,
                    size: 64,
                    color: colors.primary.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No results for "$query"',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, i) {
              final channel = results[i];
              return ListTile(
                leading: ChannelLogo(
                  logoUrl: channel.logoUrl,
                  channelName: channel.displayName,
                  size: 44,
                ),
                title: Text(channel.displayName),
                subtitle: Text(channel.groupTitle),
                trailing: const Icon(Icons.play_circle_outline),
                onTap: () => context.push(RouteNames.player, extra: channel),
              );
            },
          );
        },
      ),
    );
  }
}
