import 'package:flutter/material.dart';

class BrandingConfig {
  const BrandingConfig({
    required this.appName,
    required this.logoAssetPath,
    required this.splashLogoPath,
    required this.primaryColor,
    required this.primaryDarkColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.onPrimaryColor,
    required this.supportEmail,
    required this.supportPhone,
    required this.playlistUrl,
    required this.playlistRefreshIntervalHours,
  });

  final String appName;
  final String logoAssetPath;
  final String splashLogoPath;
  final Color primaryColor;
  final Color primaryDarkColor;
  final Color accentColor;
  final Color backgroundColor;
  final Color surfaceColor;
  final Color onPrimaryColor;
  final String supportEmail;
  final String supportPhone;
  final String playlistUrl;
  final int playlistRefreshIntervalHours;
}
