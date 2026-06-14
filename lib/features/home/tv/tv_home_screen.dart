import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'widgets/tv_row.dart';

class TvHomeScreen extends ConsumerStatefulWidget {
  const TvHomeScreen({super.key});

  @override
  ConsumerState<TvHomeScreen> createState() => _TvHomeScreenState();
}

class _TvHomeScreenState extends ConsumerState<TvHomeScreen> {
  final _scrollController = ScrollController();

  // One FocusNode per nav item
  final List<FocusNode> _navFocusNodes = List.generate(
    4,
    (i) => FocusNode(debugLabel: 'nav_$i'),
  );

  // FocusScope for content area — we request focus here when leaving nav
  final FocusScopeNode _contentScope = FocusScopeNode(debugLabel: 'tv_content');

  int _selectedNavIndex = 0;
  bool _navHasFocus = false;

  @override
  void initState() {
    super.initState();
    // Listen for focus changes on nav items
    for (int i = 0; i < _navFocusNodes.length; i++) {
      final idx = i;
      _navFocusNodes[idx].addListener(() {
        if (_navFocusNodes[idx].hasFocus) {
          setState(() {
            _selectedNavIndex = idx;
            _navHasFocus = true;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    for (final n in _navFocusNodes) {
      n.dispose();
    }
    _contentScope.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _focusNav(int index) {
    _navFocusNodes[index].requestFocus();
    setState(() {
      _selectedNavIndex = index;
      _navHasFocus = true;
    });
  }

  void _focusContent() {
    _contentScope.requestFocus();
    setState(() => _navHasFocus = false);
  }

  void _activateNavItem(int index) {
    setState(() => _selectedNavIndex = index);
    switch (index) {
      case 1:
        context.push(RouteNames.search);
      case 2:
        context.push(RouteNames.favorites);
      case 3:
        context.push(RouteNames.support);
      default:
        _focusContent();
    }
  }

  void _openChannel(Channel channel) {
    context.push(RouteNames.player, extra: channel);
  }

  @override
  Widget build(BuildContext context) {
    final branding = ref.watch(brandingProvider);
    final channelsAsync = ref.watch(channelsProvider);
    final categories = ref.watch(categoriesProvider);
    final favoritesAsync = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF080C18),
      body: Row(
        children: [
          // ── Left nav rail ──────────────────────────────────────
          _TvNavRail(
            appName: branding.appName,
            selectedIndex: _selectedNavIndex,
            navHasFocus: _navHasFocus,
            focusNodes: _navFocusNodes,
            onItemActivated: _activateNavItem,
            onFocusRight: _focusContent,
          ),

          // ── Main content area ──────────────────────────────────
          Expanded(
            child: FocusScope(
              node: _contentScope,
              onKeyEvent: (node, event) {
                // DPAD LEFT from content → jump to nav rail
                if (event is KeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                  _focusNav(_selectedNavIndex);
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: channelsAsync.when(
                data: (_) => _TvContent(
                  categories: categories,
                  favoritesAsync: favoritesAsync,
                  scrollController: _scrollController,
                  onChannelSelected: _openChannel,
                ),
                loading: () =>
                    const LoadingIndicator(message: 'Loading channels...'),
                error: (e, _) => ErrorView(
                  message: 'Could not load channels',
                  onRetry: () => ref.invalidate(channelsProvider),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Nav Rail
// ─────────────────────────────────────────────────────────────────────────────

class _TvNavRail extends StatelessWidget {
  const _TvNavRail({
    required this.appName,
    required this.selectedIndex,
    required this.navHasFocus,
    required this.focusNodes,
    required this.onItemActivated,
    required this.onFocusRight,
  });

  final String appName;
  final int selectedIndex;
  final bool navHasFocus;
  final List<FocusNode> focusNodes;
  final void Function(int) onItemActivated;
  final VoidCallback onFocusRight;

  static const _items = <({IconData icon, String label})>[
    (icon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.search_rounded, label: 'Search'),
    (icon: Icons.favorite_rounded, label: 'Favorites'),
    (icon: Icons.headset_mic_rounded, label: 'Support'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      color: const Color(0xFF0D1117),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),

          // Brand header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Icon(Icons.live_tv, color: Color(0xFF2E7DD1), size: 26),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    appName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Nav items
          ..._items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return _NavItem(
              icon: item.icon,
              label: item.label,
              isSelected: selectedIndex == i,
              focusNode: focusNodes[i],
              onActivated: () => onItemActivated(i),
              onFocusRight: onFocusRight,
              onFocusUp: i > 0 ? () => focusNodes[i - 1].requestFocus() : null,
              onFocusDown: i < _items.length - 1
                  ? () => focusNodes[i + 1].requestFocus()
                  : null,
            );
          }),
        ],
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.focusNode,
    required this.onActivated,
    required this.onFocusRight,
    this.onFocusUp,
    this.onFocusDown,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final FocusNode focusNode;
  final VoidCallback onActivated;
  final VoidCallback onFocusRight;
  final VoidCallback? onFocusUp;
  final VoidCallback? onFocusDown;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hasFocus = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    setState(() => _hasFocus = widget.focusNode.hasFocus);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = _hasFocus || widget.isSelected;

    return Focus(
      focusNode: widget.focusNode,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;

        switch (event.logicalKey) {
          case LogicalKeyboardKey.select:
          case LogicalKeyboardKey.enter:
            widget.onActivated();
            return KeyEventResult.handled;

          case LogicalKeyboardKey.arrowUp:
            widget.onFocusUp?.call();
            return KeyEventResult.handled;

          case LogicalKeyboardKey.arrowDown:
            widget.onFocusDown?.call();
            return KeyEventResult.handled;

          case LogicalKeyboardKey.arrowRight:
            widget.onFocusRight();
            return KeyEventResult.handled;

          default:
            return KeyEventResult.ignored;
        }
      },
      child: GestureDetector(
        onTap: widget.onActivated,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: _hasFocus
                ? const Color(0xFF2E7DD1).withValues(alpha: 0.25)
                : widget.isSelected
                    ? const Color(0xFF1A3A6B).withValues(alpha: 0.4)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: _hasFocus
                ? Border.all(color: const Color(0xFF2E7DD1), width: 2)
                : widget.isSelected
                    ? Border.all(
                        color: const Color(0xFF1A3A6B).withValues(alpha: 0.6),
                        width: 1)
                    : null,
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 22,
                color: highlighted
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.45),
              ),
              const SizedBox(width: 12),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight:
                      highlighted ? FontWeight.w700 : FontWeight.w400,
                  color: highlighted
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Content
// ─────────────────────────────────────────────────────────────────────────────

class _TvContent extends StatelessWidget {
  const _TvContent({
    required this.categories,
    required this.favoritesAsync,
    required this.scrollController,
    required this.onChannelSelected,
  });

  final List categories;
  final AsyncValue favoritesAsync;
  final ScrollController scrollController;
  final void Function(Channel) onChannelSelected;

  @override
  Widget build(BuildContext context) {
    final history = HistoryRepository().getRecent(limit: 10);
    final hasHistory = history.isNotEmpty;

    return ListView(
      controller: scrollController,
      children: [
        const SizedBox(height: 24),

        if (hasHistory)
          TvRow(
            title: 'Continue Watching',
            channels: history
                .map((e) => Channel(
                      id: e.channelId,
                      name: e.channelName,
                      groupTitle: e.groupTitle,
                      tvgId: '',
                      tvgName: e.channelName,
                      logoUrl: e.logoUrl,
                      streamUrl: e.streamUrl,
                      sortOrder: 0,
                    ))
                .toList(),
            onChannelSelected: onChannelSelected,
            isFirstRow: true,
          ),

        favoritesAsync.maybeWhen(
          data: (favs) {
            final favorites = favs as List<FavoriteEntry>;
            if (favorites.isEmpty) return const SizedBox.shrink();
            return TvRow(
              title: 'Favorites',
              channels: favorites
                  .map((e) => Channel(
                        id: e.channelId,
                        name: e.channelName,
                        groupTitle: e.groupTitle,
                        tvgId: '',
                        tvgName: e.channelName,
                        logoUrl: e.logoUrl,
                        streamUrl: e.streamUrl,
                        sortOrder: 0,
                      ))
                  .toList(),
              onChannelSelected: onChannelSelected,
              isFirstRow: !hasHistory,
            );
          },
          orElse: () => const SizedBox.shrink(),
        ),

        ...categories.asMap().entries.map((entry) {
          final i = entry.key;
          final cat = entry.value;
          return TvRow(
            key: ValueKey(cat.name),
            title: cat.name,
            channels: (cat.channels as List<Channel>).take(20).toList(),
            onChannelSelected: onChannelSelected,
            isFirstRow: !hasHistory && i == 0,
          );
        }),

        const SizedBox(height: 40),
      ],
    );
  }
}
