
abstract class AppRoutes {
  static const String login = '/';
  static const String otp = '/otp';
  //static const String home = '/';
  static const String home = '/home';
  static const String qrScanner = '/qr';
  static const String manualSelect = '/manual-select';
  static const String allContent = '/all-content';
  static const String bookDetail = '/book/:id';
  static const String videoPlayer = '/video/:id';
  static const String wildcard = '/:wildcard(.*)';
  static String bookDetailPath(String id) => '/book/$id';
  static String videoPlayerPath(String id) => '/video/$id';
}