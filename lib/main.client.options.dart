// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:digigyan_website/screens/all_content.dart'
    deferred as _all_content;
import 'package:digigyan_website/screens/home_page.dart' deferred as _home_page;
import 'package:digigyan_website/screens/login_page.dart'
    deferred as _login_page;
import 'package:digigyan_website/screens/manual_select.dart'
    deferred as _manual_select;
import 'package:digigyan_website/screens/qr_scanner_page.dart'
    deferred as _qr_scanner_page;

/// Default [ClientOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.client.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultClientOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ClientOptions get defaultClientOptions => ClientOptions(
  clients: {
    'all_content': ClientLoader(
      (p) => _all_content.AllContentPage(),
      loader: _all_content.loadLibrary,
    ),
    'home_page': ClientLoader(
      (p) => _home_page.HomePage(),
      loader: _home_page.loadLibrary,
    ),
    'login_page': ClientLoader(
      (p) => _login_page.LoginPage(),
      loader: _login_page.loadLibrary,
    ),
    'manual_select': ClientLoader(
      (p) => _manual_select.ManualSelectPage(),
      loader: _manual_select.loadLibrary,
    ),
    'qr_scanner_page': ClientLoader(
      (p) => _qr_scanner_page.QrScannerPage(),
      loader: _qr_scanner_page.loadLibrary,
    ),
  },
);
