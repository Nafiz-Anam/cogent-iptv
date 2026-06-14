import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../routes/app_router.dart';
import '../shared/providers/branding_provider.dart';
import 'platform_detector.dart';

class App extends ConsumerStatefulWidget {
  const App({required this.platform, super.key});

  final PlatformDetector platform;

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  late final _router = AppRouter.create(widget.platform);

  @override
  void initState() {
    super.initState();
    // Lock to portrait on mobile, allow all orientations on TV
    if (!widget.platform.isTV) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
    // Enable edge-to-edge on Android
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  Widget build(BuildContext context) {
    final branding = ref.watch(brandingProvider);
    final theme = widget.platform.isTV
        ? AppTheme.tv(branding)
        : AppTheme.mobile(branding);

    return MaterialApp.router(
      title: branding.appName,
      theme: theme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
