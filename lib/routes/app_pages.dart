import 'package:jaspr_router/jaspr_router.dart';

import '../screens/home_page.dart';
import '../screens/all_content.dart';
import '../screens/login_page.dart';
import '../screens/manual_select.dart';
import '../screens/qr_scanner_page.dart';
import 'app_routes.dart';


class AppPages {
  static final List<Route> routes = [
    Route(
      path: AppRoutes.home,
      //title: 'Home - DigiGyan',
      builder: (context, state) => const HomePage(),
    ),

    Route(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),

    // Route(
    //     path: AppRoutes.otp,
    //     title: 'Otp - DigiGyan',
    //     builder: (context, state) => const OtpPage()
    // ),

    Route(
      path: AppRoutes.qrScanner,
      builder: (context, state) => const QrScannerPage(),
    ),

    Route(
      path: AppRoutes.allContent,
      builder: (context, state) => const AllContentPage(),
    ),

    Route(
      path: AppRoutes.manualSelect,
      builder: (context, state) => const ManualSelectPage(),
    ),

    Route(
      path: AppRoutes.wildcard,
      builder: (context, state) => const LoginPage(),
    ),
  ];
}