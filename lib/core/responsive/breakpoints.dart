import 'package:flutter/widgets.dart';

/// Screen size categories for responsive layout adaptation.
enum ScreenSize { mobile, tablet, desktop }

/// Explicit responsive breakpoints for BTool Web.
abstract final class Breakpoints {
  static const double tabletMin = 600;
  static const double desktopMin = 1024;
  static const double maxContentWidth = 1400;

  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return fromWidth(width);
  }

  static ScreenSize fromWidth(double width) {
    if (width >= desktopMin) return ScreenSize.desktop;
    if (width >= tabletMin) return ScreenSize.tablet;
    return ScreenSize.mobile;
  }
}
