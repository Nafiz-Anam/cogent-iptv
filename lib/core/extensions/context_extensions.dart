import 'package:flutter/material.dart';

extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  bool get isTV => screenWidth >= 960;
  bool get isTablet => screenWidth >= 600 && screenWidth < 960;
  bool get isMobile => screenWidth < 600;
  EdgeInsets get padding => MediaQuery.paddingOf(this);
}
