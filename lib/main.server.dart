// /// The entrypoint for the **server** environment.
// library;
//
// import 'package:jaspr/dom.dart';
// import 'package:jaspr/server.dart';
// import 'app.dart';
// import 'main.server.options.dart';
//
// void main() {
//   Jaspr.initializeApp(
//     options: defaultServerOptions,
//   );
//
//   runApp(Document(
//     title: 'digigyan_web',
//
//     // Yahan hum original HTML wale <link> tags use kar rahe hain
//     head: [
//       // Google Fonts & Material Icons Link
//       link(
//           href: 'https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,1,0&display=swap',
//           rel: 'stylesheet'
//       ),
//
//       // Custom CSS File Link
//       link(
//           href: '/css/home_page.css',
//           rel: 'stylesheet'
//       ),
//       link(
//           href: '/css/manual_select.css',
//           rel: 'stylesheet'
//       ),
//       link(
//           href: '/css/all_content.css',
//           rel: 'stylesheet'
//       ),
//       link(
//           href: '/css/login_page.css',
//           rel: 'stylesheet'
//       ),
//       link(
//           href: '/css/otp_style.css',
//           rel: 'stylesheet'
//       ),
//       link(
//           href: '/css/book_video_player.css',
//           rel: 'stylesheet'
//       ),
//       script(
//         src: '/js/batch_downloader.js',
//         defer: true,
//       ),
//     ],
//
//     body: App(),
//   ));
// }


// /// The entrypoint for the **server** environment.
// library;
//
// import 'dart:io';
// import 'package:jaspr/dom.dart';
// import 'package:jaspr/server.dart';
// import 'package:shelf/shelf.dart' as shelf;
// import 'package:shelf/shelf_io.dart' as shelf_io;
// import 'app.dart';
// import 'main.server.options.dart';
//
// /// Background proxy server on port 8081 so Jaspr's main server & CLI logs
// /// stay 100% untouched.
// Future<void> _startVideoDownloadProxy() async {
//   try {
//     final handler = (shelf.Request request) async {
//       if (request.method == 'OPTIONS') {
//         return shelf.Response.ok('', headers: {
//           'Access-Control-Allow-Origin': '*',
//           'Access-Control-Allow-Methods': 'GET, OPTIONS',
//           'Access-Control-Allow-Headers': '*',
//         });
//       }
//
//       if (request.url.path == 'api/download-proxy') {
//         final targetUrl = request.url.queryParameters['url'] ?? '';
//         if (targetUrl.isEmpty ||
//             (!targetUrl.startsWith('https://') && !targetUrl.startsWith('http://'))) {
//           return shelf.Response.badRequest(
//             body: 'Invalid download URL',
//             headers: {'Access-Control-Allow-Origin': '*'},
//           );
//         }
//
//         try {
//           final parsedUri = Uri.parse(targetUrl);
//           final client = HttpClient()
//             ..autoUncompress = false
//             ..connectionTimeout = const Duration(seconds: 25);
//
//           final req = await client.getUrl(parsedUri);
//           req.followRedirects = true;
//           req.maxRedirects = 6;
//           req.headers.set(
//             HttpHeaders.userAgentHeader,
//             'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
//           );
//           req.headers.set(HttpHeaders.acceptHeader, 'video/mp4,video/*,*/*');
//           req.headers.set(
//             HttpHeaders.refererHeader,
//             '${parsedUri.scheme}://${parsedUri.host}/',
//           );
//
//           final res = await req.close();
//
//           if (res.statusCode < 200 || res.statusCode >= 300) {
//             await res.drain<void>();
//             return shelf.Response(
//               res.statusCode,
//               body: 'Upstream error: ${res.statusCode}',
//               headers: {'Access-Control-Allow-Origin': '*'},
//             );
//           }
//
//           final upstreamType = (res.headers.contentType?.mimeType ?? 'video/mp4').toLowerCase();
//           if (upstreamType.contains('text/html') ||
//               upstreamType.contains('xml') ||
//               upstreamType.contains('json')) {
//             await res.drain<void>();
//             return shelf.Response.badRequest(
//               body: 'Non-video response: $upstreamType',
//               headers: {'Access-Control-Allow-Origin': '*'},
//             );
//           }
//
//           final headers = <String, Object>{
//             'Content-Type': upstreamType.startsWith('video/') ? upstreamType : 'video/mp4',
//             'Access-Control-Allow-Origin': '*',
//             'Access-Control-Expose-Headers': 'Content-Length, Content-Type',
//             'Cache-Control': 'no-cache',
//           };
//           if (res.contentLength > 0) {
//             headers['Content-Length'] = res.contentLength.toString();
//           }
//
//           return shelf.Response(
//             200,
//             body: res,
//             headers: headers,
//           );
//         } catch (e) {
//           return shelf.Response.internalServerError(
//             body: 'Proxy error: $e',
//             headers: {'Access-Control-Allow-Origin': '*'},
//           );
//         }
//       }
//
//       return shelf.Response.notFound('Not found');
//     };
//
//     await shelf_io.serve(handler, InternetAddress.anyIPv4, 8084, shared: true);
//   } catch (_) {}
// }
//
// void main() {
//   Jaspr.initializeApp(
//     options: defaultServerOptions,
//   );
//
//   // Proxy ko background mein port 8081 par start karo
//   _startVideoDownloadProxy();
//
//   // runApp(Document(
//   //   title: 'digigyan_web',
//   //   head: [
//   //     link(
//   //       href: 'https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,1,0&display=swap',
//   //       rel: 'stylesheet',
//   //     ),
//   //     link(href: '/css/responsive_scale.css', rel: 'stylesheet'),
//   //     link(href: '/css/home_page.css', rel: 'stylesheet'),
//   //     link(href: '/css/manual_select.css', rel: 'stylesheet'),
//   //     link(href: '/css/all_content.css', rel: 'stylesheet'),
//   //     link(href: '/css/login_page.css', rel: 'stylesheet'),
//   //     link(href: '/css/otp_style.css', rel: 'stylesheet'),
//   //     link(href: '/css/book_video_player.css', rel: 'stylesheet'),
//   //     script(src: '/js/batch_downloader.js', defer: true),
//   //     link(href: '/css/qr_scanner.css', rel: 'stylesheet'),
//   //     script(src: '/js/qr_scanner.js', defer: true),
//   //   ],
//   //   body: App(),
//   // ));
//
//   runApp(Document(
//     title: 'DigiGyan',
//     head: [
//       link(rel: 'icon', type: 'image/png', href: '/logos/web-studyville-logo.png'),
//       link(rel: 'apple-touch-icon', href: '/logos/web-studyville-logo.png'),
//       link(
//         href: 'https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,1,0&display=swap',
//         rel: 'stylesheet',
//       ),
//       link(href: '/css/responsive_scale.css', rel: 'stylesheet'),
//       link(href: '/css/home_page.css', rel: 'stylesheet'),
//       link(href: '/css/manual_select.css', rel: 'stylesheet'),
//       link(href: '/css/all_content.css', rel: 'stylesheet'),
//       link(href: '/css/login_page.css', rel: 'stylesheet'),
//       link(href: '/css/otp_style.css', rel: 'stylesheet'),
//       link(href: '/css/book_video_player.css', rel: 'stylesheet'),
//       script(src: '/js/batch_downloader.js', defer: true),
//       link(href: '/css/qr_scanner.css', rel: 'stylesheet'),
//       script(src: '/js/qr_scanner.js', defer: true),
//     ],
//     body: App(),
//   ));
//
// }


library;

import 'dart:io';
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'app.dart';
import 'main.server.options.dart';

Future<shelf.Response> _handleDownloadProxy(shelf.Request request) async {
  if (request.method == 'OPTIONS') {
    return shelf.Response.ok('', headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, OPTIONS',
      'Access-Control-Allow-Headers': '*',
    });
  }

  final targetUrl = request.url.queryParameters['url'] ?? '';
  if (targetUrl.isEmpty ||
      (!targetUrl.startsWith('https://') && !targetUrl.startsWith('http://'))) {
    return shelf.Response.badRequest(
      body: 'Invalid download URL',
      headers: {'Access-Control-Allow-Origin': '*'},
    );
  }

  try {
    final parsedUri = Uri.parse(targetUrl);
    final client = HttpClient()
      ..autoUncompress = false
      ..connectionTimeout = const Duration(seconds: 25);

    final req = await client.getUrl(parsedUri);
    req.followRedirects = true;
    req.maxRedirects = 6;
    req.headers.set(
      HttpHeaders.userAgentHeader,
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
    );
    req.headers.set(HttpHeaders.acceptHeader, 'video/mp4,video/*,*/*');
    req.headers.set(
      HttpHeaders.refererHeader,
      '${parsedUri.scheme}://${parsedUri.host}/',
    );

    final res = await req.close();

    if (res.statusCode < 200 || res.statusCode >= 300) {
      await res.drain<void>();
      return shelf.Response(
        res.statusCode,
        body: 'Upstream error: ${res.statusCode}',
        headers: {'Access-Control-Allow-Origin': '*'},
      );
    }

    final upstreamType =
    (res.headers.contentType?.mimeType ?? 'video/mp4').toLowerCase();
    if (upstreamType.contains('text/html') ||
        upstreamType.contains('xml') ||
        upstreamType.contains('json')) {
      await res.drain<void>();
      return shelf.Response.badRequest(
        body: 'Non-video response: $upstreamType',
        headers: {'Access-Control-Allow-Origin': '*'},
      );
    }

    final headers = <String, Object>{
      'Content-Type':
      upstreamType.startsWith('video/') ? upstreamType : 'video/mp4',
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Expose-Headers': 'Content-Length, Content-Type',
      'Cache-Control': 'no-cache',
    };
    if (res.contentLength > 0) {
      headers['Content-Length'] = res.contentLength.toString();
    }

    return shelf.Response(
      200,
      body: res,
      headers: headers,
    );
  } catch (e) {
    return shelf.Response.internalServerError(
      body: 'Proxy error: $e',
      headers: {'Access-Control-Allow-Origin': '*'},
    );
  }
}

/// Background proxy server on port 8084 (100% untouched for local & fallback)
Future<void> _startVideoDownloadProxy() async {
  try {
    final handler = (shelf.Request request) async {
      if (request.method == 'OPTIONS' ||
          request.url.path == 'api/download-proxy') {
        return _handleDownloadProxy(request);
      }
      return shelf.Response.notFound('Not found');
    };

    await shelf_io.serve(handler, InternetAddress.anyIPv4, 8084, shared: true);
  } catch (_) {}
}

void main() async {
  Jaspr.initializeApp(
    options: defaultServerOptions,
  );

  // Proxy ko background mein port 8084 par start karo
  _startVideoDownloadProxy();

  // runApp(Document(
  //   title: 'digigyan_web',
  //   head: [
  //     link(
  //       href: 'https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,1,0&display=swap',
  //       rel: 'stylesheet',
  //     ),
  //     link(href: '/css/responsive_scale.css', rel: 'stylesheet'),
  //     link(href: '/css/home_page.css', rel: 'stylesheet'),
  //     link(href: '/css/manual_select.css', rel: 'stylesheet'),
  //     link(href: '/css/all_content.css', rel: 'stylesheet'),
  //     link(href: '/css/login_page.css', rel: 'stylesheet'),
  //     link(href: '/css/otp_style.css', rel: 'stylesheet'),
  //     link(href: '/css/book_video_player.css', rel: 'stylesheet'),
  //     script(src: '/js/batch_downloader.js', defer: true),
  //     link(href: '/css/qr_scanner.css', rel: 'stylesheet'),
  //     script(src: '/js/qr_scanner.js', defer: true),
  //   ],
  //   body: App(),
  // ));

  final jasprHandler = serveApp((request, render) {
    return render(Document(
      title: 'StudyVille',
      head: [
        link(rel: 'icon', type: 'image/png', href: '/logos/web-studyville-logo.png'),
        link(rel: 'apple-touch-icon', href: '/logos/web-studyville-logo.png'),
        link(
          href: 'https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,400,1,0&display=swap',
          rel: 'stylesheet',
        ),
        link(href: '/css/responsive_scale.css', rel: 'stylesheet'),
        link(href: '/css/home_page.css', rel: 'stylesheet'),
        link(href: '/css/manual_select.css', rel: 'stylesheet'),
        link(href: '/css/all_content.css', rel: 'stylesheet'),
        link(href: '/css/login_page.css', rel: 'stylesheet'),
        link(href: '/css/otp_style.css', rel: 'stylesheet'),
        link(href: '/css/book_video_player.css', rel: 'stylesheet'),
        script(src: '/js/batch_downloader.js', defer: true),
        link(href: '/css/qr_scanner.css', rel: 'stylesheet'),
        script(src: '/js/qr_scanner.js', defer: true),
      ],
      body: App(),
    ));
  });

  final mainHandler = (shelf.Request request) async {
    if (request.url.path == 'api/download-proxy') {
      return _handleDownloadProxy(request);
    }
    return jasprHandler(request);
  };

  var reloadLock = activeReloadLock = Object();
  final port = int.tryParse(Platform.environment['PORT'] ?? '8085') ?? 8085;
  final server = await shelf_io.serve(
    mainHandler,
    InternetAddress.anyIPv4,
    port,
    shared: true,
  );

  if (reloadLock != activeReloadLock) {
    server.close();
    return;
  }

  activeServer?.close();
  activeServer = server;

  print('DigiGyan is live at http://${server.address.host}:${server.port}');
}

HttpServer? activeServer;
Object? activeReloadLock;