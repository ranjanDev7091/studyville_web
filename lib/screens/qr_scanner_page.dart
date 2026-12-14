

import 'dart:convert';
import 'package:jaspr/dom.dart' hide Color;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import '../models/manual_models.dart';
import '../services/api_service.dart';
import '../widgets/book_video_player.dart';

@client
class QrScannerPage extends StatefulComponent {
  const QrScannerPage({Key? key}) : super(key: key);

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  // 'starting' | 'scanning' | 'fetching' | 'error'
  String scannerState = 'starting';
  String statusText = 'Requesting camera permissions...';
  String? errorMessage;

  BookDetailModel? scannedBook;
  String scannedCoverUrl = '';
  bool isWatchingVideo = false;
  String? resourceNotice;

  web.EventListener? _statusListener;
  web.EventListener? _scannedListener;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _registerScannerEvents();
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _startCamera();
      });
    }
  }

  @override
  void dispose() {
    if (kIsWeb) {
      web.window.dispatchEvent(web.CustomEvent('dg-qr-stop'));
      if (_statusListener != null) {
        web.window.removeEventListener('dg-qr-status', _statusListener);
      }
      if (_scannedListener != null) {
        web.window.removeEventListener('dg-qr-scanned', _scannedListener);
      }
    }
    super.dispose();
  }

  void _registerScannerEvents() {
    _statusListener = ((web.Event event) {
      if (!mounted) return;
      try {
        final raw = (event as web.CustomEvent).detail?.toString() ?? '';
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final st = map['status']?.toString() ?? 'scanning';
        final msg = map['message']?.toString() ?? 'Scanning for magic...';
        setState(() {
          scannerState = st;
          statusText = msg;
          errorMessage = st == 'error' ? msg : null;
        });
      } catch (_) {}
    }).toJS;

    _scannedListener = ((web.Event event) {
      if (!mounted) return;
      final rawQr = (event as web.CustomEvent).detail?.toString() ?? '';
      _handleScannedQrCode(rawQr.trim());
    }).toJS;

    web.window.addEventListener('dg-qr-status', _statusListener);
    web.window.addEventListener('dg-qr-scanned', _scannedListener);
  }

  void _startCamera() {
    if (!kIsWeb) return;
    setState(() {
      scannerState = 'starting';
      statusText = 'Requesting camera permissions...';
      errorMessage = null;
      scannedBook = null;
      scannedCoverUrl = '';
      resourceNotice = null;
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      web.window.dispatchEvent(
        web.CustomEvent(
          'dg-qr-start',
          web.CustomEventInit(detail: 'dg-qr-reader-box'.toJS),
        ),
      );
    });
  }

  int? _extractBookIdFromQr(String raw) {
    if (raw.isEmpty) return null;

    final directInt = int.tryParse(raw);
    if (directInt != null && directInt > 0) return directInt;

    if (raw.startsWith('{') && raw.endsWith('}')) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        for (final key in ['book_id', 'bookId', 'PR_BOOK_ID', 'id']) {
          if (map[key] != null) {
            final parsed = int.tryParse(map[key].toString());
            if (parsed != null && parsed > 0) return parsed;
          }
        }
      } catch (_) {}
    }

    final uri = Uri.tryParse(raw);
    if (uri != null) {
      for (final qKey in ['bookId', 'book_id', 'id', 'PR_BOOK_ID']) {
        final qVal = uri.queryParameters[qKey];
        if (qVal != null) {
          final parsed = int.tryParse(qVal);
          if (parsed != null && parsed > 0) return parsed;
        }
      }
      for (final seg in uri.pathSegments.reversed) {
        final parsed = int.tryParse(seg);
        if (parsed != null && parsed > 0) return parsed;
      }
    }

    final match = RegExp(r'\d+').firstMatch(raw);
    if (match != null) {
      return int.tryParse(match.group(0)!);
    }
    return null;
  }

  Future<void> _handleScannedQrCode(String rawQr) async {
    if (rawQr.trim().isEmpty) return;

    setState(() {
      scannerState = 'fetching';
      statusText = 'Fetching book magic...';
      errorMessage = null;
      scannedCoverUrl = '';
      resourceNotice = null;
    });

    // Step 1: QR code se book-scan-by-qrcode API hit karo
    final scannedBasic = await ApiService.scanBookByQrCode(rawQr.trim());
    if (!mounted) return;

    int? bookId = scannedBasic?.id;
    final coverFromQr = scannedBasic?.url.trim() ?? '';

    // Fallback agar direct numeric QR ho
    if (bookId == null || bookId <= 0) {
      bookId = _extractBookIdFromQr(rawQr);
    }

    if (bookId == null || bookId <= 0) {
      setState(() {
        scannerState = 'error';
        errorMessage = 'No book found for QR code "$rawQr".';
      });
      return;
    }

    // Step 2: PR_ID se book ka poora data lao
    final detail = await ApiService.fetchBookDetails(bookId);
    if (!mounted) return;

    if (detail == null) {
      setState(() {
        scannerState = 'error';
        errorMessage = 'Book details could not be loaded. Please try again.';
      });
      return;
    }

    if (kIsWeb && detail.id > 0) {
      ApiService.trackUserActivity(contentId: detail.id, contentType: 'book');
    }

    setState(() {
      scannerState = 'scanning';
      scannedCoverUrl = coverFromQr;
      scannedBook = detail;
    });
  }

  void _goBackToHome(BuildContext context) {
    if (kIsWeb) {
      web.window.dispatchEvent(web.CustomEvent('dg-qr-stop'));
      try {
        Router.of(context).replace('/home');
      } catch (_) {}
      // Guaranteed navigation to /home agar router same route par stuck ho
      Future.delayed(const Duration(milliseconds: 60), () {
        if (web.window.location.pathname != '/home') {
          web.window.location.assign('/home');
        }
      });
    }
  }

  void _showNotice(String msg) {
    setState(() => resourceNotice = msg);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && resourceNotice == msg) {
        setState(() => resourceNotice = null);
      }
    });
  }

  @override
  Component build(BuildContext context) {
    // 1. Video Player View
    if (isWatchingVideo && scannedBook != null) {
      final coverUrl = scannedBook!.icon.trim().isNotEmpty
          ? scannedBook!.icon.trim()
          : scannedCoverUrl;
      return BookVideoPlayer(
        bookId: scannedBook!.id,
        bookTitle: scannedBook!.name,
        seriesName: scannedBook!.category.name,
        bookCoverUrl: coverUrl,
        videos: scannedBook!.videoData,
        onBack: () {
          setState(() => isWatchingVideo = false);
        },
      );
    }

    // 2. Scanned Book Learning Resources View (Exact Manual Select UI)
    if (scannedBook != null) {
      return _buildLearningResourcesView(context);
    }

    // 3. Default Magic Scanner View
    return div(classes: 'qr-page-wrapper', [
      // Top-Left Back Button
      div(
        classes: 'qr-top-nav',
        attributes: {
          'style':
          'width: 100%; max-width: 68rem; display: flex; justify-content: flex-start; align-items: center; padding: 0 1rem; box-sizing: border-box;',
        },
        [
          button(
            type: ButtonType.button,
            classes: 'qr-back-pill-btn',
            events: {'click': (e) => _goBackToHome(context)},
            [
              span(
                classes: 'material-symbols-outlined',
                attributes: {'style': 'font-size: 1.15rem;'},
                [text('arrow_back')],
              ),
              text('Back'),
            ],
          ),
        ],
      ),

      // Header
      div(classes: 'qr-header-box', [
        h1(classes: 'qr-main-title', [text('Magic Scanner')]),
        p(classes: 'qr-sub-title', [
          text("Point your camera at a book's QR code!"),
        ]),
      ]),

      // Scanner Card
      div(classes: 'qr-scanner-card', [
        div(classes: 'qr-viewport-shell', [
          div(id: 'dg-qr-reader-box', []),

          if (scannerState == 'scanning')
            div(classes: 'qr-frame-overlay', [
              div(classes: 'qr-corner tl', []),
              div(classes: 'qr-corner tr', []),
              div(classes: 'qr-corner bl', []),
              div(classes: 'qr-corner br', []),
              div(classes: 'qr-scan-laser', []),
            ]),

          if (scannerState != 'scanning')
            div(classes: 'qr-state-overlay', [
              div(classes: 'qr-cam-icon-circle', [
                span(
                  classes: 'material-symbols-outlined',
                  attributes: {'style': 'font-size: 2rem;'},
                  [
                    text(
                      scannerState == 'error'
                          ? 'no_photography'
                          : 'qr_code_scanner',
                    ),
                  ],
                ),
              ]),
              p(
                attributes: {
                  'style':
                  'margin: 0; font-size: 0.92rem; font-weight: 800; color: #334155;',
                },
                [
                  text(
                    scannerState == 'error'
                        ? (errorMessage ?? 'Camera unavailable')
                        : statusText,
                  ),
                ],
              ),
              if (scannerState == 'error')
                button(
                  type: ButtonType.button,
                  classes: 'qr-retry-cam-btn',
                  events: {'click': (e) => _startCamera()},
                  [
                    span(
                      classes: 'material-symbols-outlined',
                      attributes: {'style': 'font-size: 1.1rem;'},
                      [text('videocam')],
                    ),
                    text('Scan Again'),
                  ],
                ),
            ]),
        ]),

        div(classes: 'qr-status-pill', [
          span(classes: 'qr-pulse-dot', []),
          text(
            scannerState == 'scanning'
                ? 'Scanning for magic...'
                : (scannerState == 'fetching'
                ? 'Loading book...'
                : 'Camera Scanner Ready'),
          ),
        ]),
      ]),
    ]);
  }

  /// Exact Manual Select Learning Resources UI
  Component _buildLearningResourcesView(BuildContext context) {
    final book = scannedBook!;
    final coverUrl = book.icon.trim().isNotEmpty
        ? book.icon.trim()
        : scannedCoverUrl;
    final hasVideos = book.videoData.isNotEmpty;
    final hasFlipbook = book.ebookUrl.trim().isNotEmpty;
    final hasSelfEvaluate = book.activityUrl.trim().isNotEmpty;
    final hasTaskGenerator = book.tgUrl.trim().isNotEmpty;

    return div(
      attributes: {
        'style':
        'min-height: 100vh; width: 100%; background: linear-gradient(135deg, #FFFDF5 0%, #FFF7E0 100%); padding: 2rem 1.5rem; box-sizing: border-box; font-family: "Nunito", sans-serif; display: flex; flex-direction: column; align-items: center;',
      },
      [
        div(
          attributes: {
            'style': 'width: 100%; max-width: 62rem; display: flex; flex-direction: column; gap: 1.5rem;',
          },
          [
            // Top-Left Back Pill Buttons
            div(
              attributes: {
                'style':
                'display: flex; align-items: center; justify-content: flex-start; gap: 0.75rem; flex-wrap: wrap;',
              },
              [
                button(
                  type: ButtonType.button,
                  events: {'click': (e) => _startCamera()},
                  attributes: {
                    'style':
                    'display: inline-flex; align-items: center; gap: 0.5rem; padding: 0.65rem 1.25rem; border-radius: 999px; background: #FFFFFF; color: #D69A1E; border: 1.5px solid #F5DF9E; font-size: 0.9rem; font-weight: 800; cursor: pointer; box-shadow: 0 4px 12px rgba(214, 154, 30, 0.1);',
                  },
                  [
                    span(
                      classes: 'material-symbols-outlined',
                      attributes: {'style': 'font-size: 1.15rem;'},
                      [text('arrow_back')],
                    ),
                    text('Back to Scanner'),
                  ],
                ),
                button(
                  type: ButtonType.button,
                  events: {'click': (e) => _goBackToHome(context)},
                  attributes: {
                    'style':
                    'display: inline-flex; align-items: center; gap: 0.45rem; padding: 0.65rem 1.15rem; border-radius: 999px; background: #FFF6D6; color: #D69A1E; border: 1.5px solid #F5DF9E; font-size: 0.88rem; font-weight: 800; cursor: pointer;',
                  },
                  [
                    span(
                      classes: 'material-symbols-outlined',
                      attributes: {'style': 'font-size: 1.1rem;'},
                      [text('home')],
                    ),
                    text('Home'),
                  ],
                ),
              ],
            ),

            // Main 2-Column Layout
            div(
              attributes: {
                'style':
                'display: flex; flex-wrap: wrap; gap: 1.75rem; align-items: stretch; width: 100%;',
              },
              [
                // Left Card: Book Cover + Title + Series
                div(
                  attributes: {
                    'style':
                    'flex: 0 0 18.5rem; max-width: 100%; background: #FFFFFF; border-radius: 1.5rem; padding: 1.5rem; box-sizing: border-box; box-shadow: 0 12px 32px rgba(214, 154, 30, 0.1); display: flex; flex-direction: column; align-items: center; text-align: center; gap: 0.9rem;',
                  },
                  [
                    if (coverUrl.isNotEmpty)
                      img(
                        src: coverUrl,
                        alt: book.name,
                        attributes: {
                          'style':
                          'width: 100%; max-width: 14.5rem; aspect-ratio: 3 / 4; object-fit: cover; border-radius: 1rem; box-shadow: 0 8px 20px rgba(180, 120, 10, 0.14);',
                        },
                      )
                    else
                      div(
                        attributes: {
                          'style':
                          'width: 100%; max-width: 14.5rem; aspect-ratio: 3 / 4; border-radius: 1rem; background: linear-gradient(135deg, #FFF7E0 0%, #FCE6A4 100%); color: #D69A1E; display: flex; align-items: center; justify-content: center;',
                        },
                        [
                          span(
                            classes: 'material-symbols-outlined',
                            attributes: {'style': 'font-size: 3.5rem;'},
                            [text('auto_stories')],
                          ),
                        ],
                      ),

                    h2(
                      attributes: {
                        'style':
                        'margin: 0.25rem 0 0 0; font-size: 1.15rem; font-weight: 900; color: #1E2430; line-height: 1.3;',
                      },
                      [text(book.name)],
                    ),

                    if (book.category.name.isNotEmpty)
                      p(
                        attributes: {
                          'style':
                          'margin: 0; font-size: 0.88rem; font-weight: 700; color: #94A3B8;',
                        },
                        [text(book.category.name)],
                      ),
                  ],
                ),

                // Right Card: Learning Resources 2x2 Grid
                div(
                  attributes: {
                    'style':
                    'flex: 1 1 28rem; background: #FFFFFF; border-radius: 1.5rem; padding: 2rem; box-sizing: border-box; box-shadow: 0 12px 32px rgba(214, 154, 30, 0.1); display: flex; flex-direction: column; justify-content: center; gap: 1.5rem;',
                  },
                  [
                    div([
                      h2(
                        attributes: {
                          'style':
                          'margin: 0; font-size: 1.75rem; font-weight: 900; color: #1E2430; display: flex; align-items: center; gap: 0.5rem;',
                        },
                        [text('Learning Resources 🚀')],
                      ),
                      p(
                        attributes: {
                          'style':
                          'margin: 0.35rem 0 0 0; font-size: 0.98rem; font-weight: 700; color: #94A3B8;',
                        },
                        [text('Choose your adventure and start learning!')],
                      ),
                    ]),

                    if (resourceNotice != null)
                      div(
                        attributes: {
                          'style':
                          'padding: 0.7rem 1rem; border-radius: 0.75rem; background: #FEF3C7; color: #92400E; font-size: 0.85rem; font-weight: 800;',
                        },
                        [text(resourceNotice!)],
                      ),

                    // 2x2 Resource Cards Grid
                    div(
                      attributes: {
                        'style':
                        'display: grid; grid-template-columns: repeat(auto-fit, minmax(12rem, 1fr)); gap: 1.15rem;',
                      },
                      [
                        // 1. Watch Video (Coral Red)
                        _buildResourceTile(
                          title: 'Watch Video',
                          iconName: 'movie',
                          accentColor: '#F05252',
                          bgTint: '#FEF2F2',
                          onTap: () {
                            if (hasVideos) {
                              setState(() => isWatchingVideo = true);
                            } else {
                              _showNotice('No animation videos available for this book.');
                            }
                          },
                        ),

                        // 2. Flipbook (Royal Blue)
                        _buildResourceTile(
                          title: 'Flipbook',
                          iconName: 'menu_book',
                          accentColor: '#3B82F6',
                          bgTint: '#EFF6FF',
                          onTap: () {
                            if (hasFlipbook && kIsWeb) {
                              web.window.open(book.ebookUrl.trim(), '_blank');
                            } else {
                              _showNotice('Flipbook is not available for this book.');
                            }
                          },
                        ),

                        // 3. Self Evaluate (Emerald Green)
                        _buildResourceTile(
                          title: 'Self Evaluate',
                          iconName: 'quiz',
                          accentColor: '#10B981',
                          bgTint: '#ECFDF5',
                          onTap: () {
                            if (hasSelfEvaluate && kIsWeb) {
                              web.window.open(book.activityUrl.trim(), '_blank');
                            } else {
                              _showNotice('Self Evaluate is not available for this book.');
                            }
                          },
                        ),

                        // 4. Task Generator (Amber Orange)
                        _buildResourceTile(
                          title: 'Task Generator',
                          iconName: 'assignment',
                          accentColor: '#F59E0B',
                          bgTint: '#FFFBEB',
                          onTap: () {
                            if (hasTaskGenerator && kIsWeb) {
                              web.window.open(book.tgUrl.trim(), '_blank');
                            } else {
                              _showNotice('Task Generator is not available for this book.');
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Component _buildResourceTile({
    required String title,
    required String iconName,
    required String accentColor,
    required String bgTint,
    required void Function() onTap,
  }) {
    return button(
      type: ButtonType.button,
      events: {'click': (e) => onTap()},
      attributes: {
        'style':
        'display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 0.7rem; padding: 1.5rem 1rem; border-radius: 1.15rem; background: #FFFFFF; border: 2px solid $accentColor; border-bottom: 5px solid $accentColor; cursor: pointer; transition: transform 0.15s ease;',
      },
      [
        div(
          attributes: {
            'style':
            'width: 2.85rem; height: 2.85rem; border-radius: 0.75rem; background: $bgTint; color: $accentColor; display: flex; align-items: center; justify-content: center;',
          },
          [
            span(
              classes: 'material-symbols-outlined',
              attributes: {'style': 'font-size: 1.55rem;'},
              [text(iconName)],
            ),
          ],
        ),
        span(
          attributes: {
            'style':
            'font-size: 0.98rem; font-weight: 900; color: $accentColor;',
          },
          [text(title)],
        ),
      ],
    );
  }
}