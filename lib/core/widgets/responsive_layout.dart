class ResponsiveLayout {
  static const double tablet = 768;
  static const double desktop = 1200;

  static bool isTablet(double width) => width >= tablet && width < desktop;
  static bool isDesktop(double width) => width >= desktop;

  static double maxContentWidth(double screenWidth) {
    if (isDesktop(screenWidth)) return 1320;
    if (isTablet(screenWidth)) return 980;
    return screenWidth;
  }
}
