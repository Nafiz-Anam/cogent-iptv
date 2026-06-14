import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';

import 'app/app.dart';
import 'app/platform_detector.dart';
import 'core/utils/logger.dart';
import 'services/storage/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize MediaKit (must be before runApp)
  MediaKit.ensureInitialized();

  // Initialize Hive storage
  await HiveService.instance.initialize();

  // Detect platform (TV vs Mobile)
  final platform = await PlatformDetector.detect();
  AppLogger.info('Platform: ${platform.isTV ? "Android TV" : "Mobile"}');

  runApp(
    ProviderScope(
      child: App(platform: platform),
    ),
  );
}
