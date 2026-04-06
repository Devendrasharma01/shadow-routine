import 'package:flutter/widgets.dart';

class ResponsiveHelper {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double _safeAreaHorizontal;
  static late double _safeAreaVertical;
  static late double safeWidth;
  static late double safeHeight;
  static late double scaleFactor;

  void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;

    _safeAreaHorizontal =
        _mediaQueryData.padding.left + _mediaQueryData.padding.right;
    _safeAreaVertical =
        _mediaQueryData.padding.top + _mediaQueryData.padding.bottom;
    safeWidth = screenWidth - _safeAreaHorizontal;
    safeHeight = screenHeight - _safeAreaVertical;

    // Use a base width for scaling (e.g., iPhone 11/12/13 width of 390)
    // This factor helps maintain font proportions across devices.
    scaleFactor = screenWidth / 390;
  }

  // Returns a percentage of screen width
  static double w(double percent) => screenWidth * (percent / 100);

  // Returns a percentage of screen height
  static double h(double percent) => screenHeight * (percent / 100);

  // Scaled font size based on screen width
  static double sp(double fontSize) => fontSize * scaleFactor;

  // Scaling factor for padding or icons based on width/height average
  static double dp(double size) {
    double factor = screenWidth / 390;
    return size * factor;
  }

  // Check if device is a tablet
  static bool isTablet() {
    double shortestSide = _mediaQueryData.size.shortestSide;
    return shortestSide >= 600;
  }

  // Dynamic aspect ratio calculation for grids
  static double getChildAspectRatio({
    required double baseWidth,
    required double baseHeight,
  }) {
    // Adjust aspect ratio based on screen width to avoid overflow
    double factor = screenWidth / 390;
    return (baseWidth * factor) / (baseHeight * factor);
  }
}

// Extension for easier access in widgets
extension ResponsiveSizeExtension on num {
  double get w => ResponsiveHelper.w(toDouble());
  double get h => ResponsiveHelper.h(toDouble());
  double get sp => ResponsiveHelper.sp(toDouble());
  double get dp => ResponsiveHelper.dp(toDouble());
}
