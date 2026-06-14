import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/branding_config.dart';

class AppTheme {
  AppTheme._();

  static ThemeData mobile(BrandingConfig config) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: config.primaryColor,
      primary: config.primaryColor,
      onPrimary: config.onPrimaryColor,
      secondary: config.accentColor,
      surface: config.surfaceColor,
      onSurface: const Color(0xFF1A1A2E),
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: config.backgroundColor,
      
      appBarTheme: AppBarTheme(
        backgroundColor: config.primaryColor,
        foregroundColor: config.onPrimaryColor,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: const TextStyle(
          
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: Colors.white,
        shadowColor: config.primaryColor.withValues(alpha: 0.15),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: config.surfaceColor,
        selectedColor: config.primaryColor,
        labelStyle: const TextStyle( fontSize: 13),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: config.surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: config.primaryColor.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: config.primaryColor.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: config.primaryColor, width: 2),
        ),
        hintStyle: TextStyle(
          color: config.primaryColor.withOpacity(0.4),
          
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: config.primaryColor,
          foregroundColor: config.onPrimaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: config.primaryColor,
      ),
      textTheme: _buildTextTheme(dark: false),
    );
  }

  static ThemeData tv(BrandingConfig config) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: config.primaryDarkColor,
      primary: config.primaryDarkColor,
      onPrimary: Colors.white,
      secondary: config.accentColor,
      surface: const Color(0xFF0A0E1A),
      onSurface: Colors.white,
      surfaceContainerHighest: const Color(0xFF141828),
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF080C18),
      
      cardTheme: const CardThemeData(
        elevation: 0,
        color: Color(0xFF141828),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      textTheme: _buildTextTheme(dark: true),
    );
  }

  static TextTheme _buildTextTheme({required bool dark}) {
    final baseColor = dark ? Colors.white : const Color(0xFF1A1A2E);
    final secondaryColor =
        dark ? Colors.white70 : const Color(0xFF1A1A2E).withOpacity(0.6);

    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        color: baseColor,
        
      ),
      displayMedium: TextStyle(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        color: baseColor,
        
      ),
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: baseColor,
        
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: baseColor,
        
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: baseColor,
        
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: baseColor,
        
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: baseColor,
        
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: baseColor,
        
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: baseColor,
        
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: secondaryColor,
        
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: secondaryColor,
        
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: baseColor,
        
        letterSpacing: 0.5,
      ),
    );
  }
}
