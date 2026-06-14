import 'package:go_router/go_router.dart';

import '../app/platform_detector.dart';
import '../features/categories/category_screen.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/support/support_screen.dart';
import '../features/home/mobile/home_screen.dart';
import '../features/home/tv/tv_home_screen.dart';
import '../features/player/mobile/player_screen.dart';
import '../features/player/tv/tv_player_screen.dart';
import '../features/search/search_screen.dart';
import '../features/splash/splash_screen.dart';
import '../models/channel.dart';
import 'route_names.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create(PlatformDetector platform) {
    return GoRouter(
      initialLocation: RouteNames.splash,
      debugLogDiagnostics: false,
      routes: [
        GoRoute(
          path: RouteNames.splash,
          builder: (_, __) => const SplashScreen(),
        ),
        GoRoute(
          path: RouteNames.home,
          builder: (_, __) => platform.isTV
              ? const TvHomeScreen()
              : const HomeScreen(),
        ),
        GoRoute(
          path: RouteNames.category,
          builder: (context, state) {
            final categoryName = state.extra as String? ?? '';
            return CategoryScreen(categoryName: categoryName);
          },
        ),
        GoRoute(
          path: RouteNames.search,
          builder: (_, __) => const SearchScreen(),
        ),
        GoRoute(
          path: RouteNames.player,
          builder: (context, state) {
            final channel = state.extra as Channel;
            return platform.isTV
                ? TvPlayerScreen(channel: channel)
                : PlayerScreen(channel: channel);
          },
        ),
        GoRoute(
          path: RouteNames.favorites,
          builder: (_, __) => const FavoritesScreen(),
        ),
        GoRoute(
          path: RouteNames.support,
          builder: (_, __) => const SupportScreen(),
        ),
      ],
    );
  }
}
