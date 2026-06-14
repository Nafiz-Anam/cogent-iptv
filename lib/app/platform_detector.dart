import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

class PlatformDetector {
  PlatformDetector._({required this.isTV});

  final bool isTV;

  static Future<PlatformDetector> detect() async {
    if (!defaultTargetPlatform.name.contains('android')) {
      return PlatformDetector._(isTV: false);
    }

    try {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      // UI mode: 4 = TV, 3 = Car, 2 = Desk, 1 = Normal/Handheld
      final uiMode = androidInfo.systemFeatures;
      final isTV = uiMode.contains('android.software.leanback') ||
          uiMode.contains('android.hardware.type.television');
      return PlatformDetector._(isTV: isTV);
    } catch (_) {
      return PlatformDetector._(isTV: false);
    }
  }
}
