// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:digigyan_website/constants/theme.dart' as _theme;
import 'package:digigyan_website/screens/all_content.dart' as _all_content;
import 'package:digigyan_website/screens/home_page.dart' as _home_page;
import 'package:digigyan_website/screens/login_page.dart' as _login_page;
import 'package:digigyan_website/screens/manual_select.dart' as _manual_select;
import 'package:digigyan_website/screens/qr_scanner_page.dart'
    as _qr_scanner_page;
import 'package:digigyan_website/app.dart' as _app;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'main.client.dart.js',
  clients: {
    _all_content.AllContentPage: ClientTarget<_all_content.AllContentPage>(
      'all_content',
    ),
    _home_page.HomePage: ClientTarget<_home_page.HomePage>('home_page'),
    _login_page.LoginPage: ClientTarget<_login_page.LoginPage>('login_page'),
    _manual_select.ManualSelectPage:
        ClientTarget<_manual_select.ManualSelectPage>('manual_select'),
    _qr_scanner_page.QrScannerPage:
        ClientTarget<_qr_scanner_page.QrScannerPage>('qr_scanner_page'),
  },
  styles: () => [..._theme.styles, ..._app.App.styles],
);
