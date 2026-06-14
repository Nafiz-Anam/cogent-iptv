import 'package:flutter/material.dart';
import 'branding_config.dart';

/// Active ISP configuration — swap this object to rebrand for a different ISP.
const BrandingConfig ispConfig = BrandingConfig(
  appName: 'Cogent Broadband IPTV',
  logoAssetPath: 'assets/images/logo.png',
  splashLogoPath: 'assets/images/splash_logo.png',

  // Cogent Broadband brand palette — blue & white
  primaryColor: Color(0xFF1A3A6B),      // Cogent deep navy blue
  primaryDarkColor: Color(0xFF0D2447),  // Darker navy for TV backgrounds
  accentColor: Color(0xFF2E7DD1),       // Cogent medium blue
  backgroundColor: Color(0xFFFFFFFF),   // White
  surfaceColor: Color(0xFFF4F7FB),      // Off-white with blue tint
  onPrimaryColor: Color(0xFFFFFFFF),    // White text on blue

  supportEmail: 'info@cogentbroadband.net',
  supportPhone: '09638009244',

  playlistUrl: 'http://198.195.239.50/',
  playlistRefreshIntervalHours: 6,
);
