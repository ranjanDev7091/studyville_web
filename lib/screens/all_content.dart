
import 'dart:async';
import 'dart:convert';
import 'package:jaspr/dom.dart' hide Color;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import '../constants/rs_color.dart';
import '../models/category_model.dart';
import '../models/manual_models.dart';
import '../services/api_service.dart';
import '../services/favorite_manager.dart';
import '../widgets/book_video_player.dart';
import '../widgets/style/rs_style.dart';
import '../widgets/style/rs_t_i_b.dart';

class _BatchVideoTask {
  final VideoDataModel video;
  String status;
  int progress;

  _BatchVideoTask({
    required this.video,
    this.status = 'wait',
    this.progress = 0,
  });
}

@client
class AllContentPage extends StatefulComponent {
  const AllContentPage({Key? key}) : super(key: key);

  @override
  State<AllContentPage> createState() => _AllContentPageState();
}

class _AllContentPageState extends State<AllContentPage> {
  // Views: 'series_selection' | 'loading' | 'slow_network' | 'library'
  String currentView = 'series_selection';
  String activeTab = 'Flipbooks'; // 'Flipbooks' | 'Animations' | 'Test'

  bool isSidebarOpen = false;
  bool isProfileOpen = false;
  bool isLoadingSeries = true;
  String seriesSearchQuery = '';
  String bookSearchQuery = '';
  String? statusMessage;
  String? popupMessage;
  int? loadingBookActionId;
  String? loadingBookActionType;

  Timer? _slowNetworkTimer;

  // Dynamic API Data
  List<CategoryModel> seriesList = [];
  List<ClassModel> gradeList = [];
  List<BookModel> booksList = [];

  CategoryModel? selectedSeries;
  ClassModel? selectedGrade;

  final Map<int, BookDetailModel> _bookDetailsCache = {};
  final Map<int, Future<BookDetailModel?>> _inFlightDetailRequests = {};

  // Video Player State
  bool isWatchingVideo = false;
  BookDetailModel? activePlayerBookDetail;

  // Download Magic Modal State (Animations Multi-Video Download)
  bool isDownloadModalOpen = false;
  bool isGatheringVideos = false;
  bool isBatchDownloading = false;
  String downloadModalBookTitle = '';
  List<_BatchVideoTask> batchVideoTasks = [];

  // Static JS Event Listeners
  web.EventListener? _progressListener;
  web.EventListener? _cancelledListener;
  web.EventListener? _finishedListener;
  web.EventListener? _popStateListener;

  static const List<String> _cardThemes = [
    'card-theme-coral',
    'card-theme-mint',
    'card-theme-yellow',
    'card-theme-purple',
    'card-theme-peach',
    'card-theme-blue',
  ];

  @override
  void initState() {
    super.initState();
    FavoriteManager.instance.addListener(_onFavoriteUpdated);
    if (kIsWeb) {
      _setupDownloadEventListeners();
      _setupBrowserBackHandler();
      _bootstrapPage();
    }
  }

  @override
  void dispose() {
    _slowNetworkTimer?.cancel();
    FavoriteManager.instance.removeListener(_onFavoriteUpdated);
    if (kIsWeb) {
      if (_progressListener != null) {
        web.window.removeEventListener('dg-download-progress', _progressListener);
      }
      if (_cancelledListener != null) {
        web.window.removeEventListener('dg-download-cancelled', _cancelledListener);
      }
      if (_finishedListener != null) {
        web.window.removeEventListener('dg-download-finished', _finishedListener);
      }
      if (_popStateListener != null) {
        web.window.removeEventListener('popstate', _popStateListener);
      }
    }
    super.dispose();
  }

  void _onFavoriteUpdated() {
    if (mounted) setState(() {});
  }

  void _setupBrowserBackHandler() {
    web.window.history.replaceState(
      {'dg_view': 'series_selection'}.jsify(),
      '',
      web.window.location.href,
    );

    _popStateListener = ((web.Event event) {
      if (!mounted) return;

      // 1. Video player open ho to pehle library par wapas aao
      if (isWatchingVideo) {
        setState(() => isWatchingVideo = false);
        return;
      }

      // 2. Download modal ya Not Available popup open ho to usse close karo
      if (isDownloadModalOpen && !isBatchDownloading) {
        setState(() {
          isDownloadModalOpen = false;
          batchVideoTasks = [];
        });
        return;
      }
      if (popupMessage != null) {
        setState(() => popupMessage = null);
        return;
      }

      // 3. Library view se Explore All Series par wapas aao
      if (currentView == 'library' || currentView == 'loading' || currentView == 'slow_network') {
        _cancelSlowTimer();
        setState(() {
          currentView = 'series_selection';
          selectedSeries = null;
          selectedGrade = null;
          gradeList = [];
          booksList = [];
          statusMessage = null;
        });
      }
    }).toJS;

    web.window.addEventListener('popstate', _popStateListener);
  }

  void _pushHistoryView(String viewName) {
    if (!kIsWeb) return;
    web.window.history.pushState(
      {'dg_view': viewName}.jsify(),
      '',
      web.window.location.href,
    );
  }

  void _setupDownloadEventListeners() {
    _progressListener = ((web.Event event) {
      if (!mounted) return;
      try {
        final rawDetail = (event as web.CustomEvent).detail;
        if (rawDetail == null) return;
        final map = jsonDecode(rawDetail.toString()) as Map<String, dynamic>;
        final idx = map['index'] as int? ?? -1;
        final status = map['status']?.toString() ?? 'downloading';
        final progress = map['progress'] as int? ?? 0;

        if (idx >= 0 && idx < batchVideoTasks.length) {
          setState(() {
            batchVideoTasks[idx].status = status;
            batchVideoTasks[idx].progress = progress;
          });
        }
      } catch (_) {}
    }).toJS;

    _cancelledListener = ((web.Event event) {
      if (!mounted) return;
      setState(() => isBatchDownloading = false);
    }).toJS;

    _finishedListener = ((web.Event event) {
      if (!mounted) return;
      setState(() => isBatchDownloading = false);
    }).toJS;

    web.window.addEventListener('dg-download-progress', _progressListener);
    web.window.addEventListener('dg-download-cancelled', _cancelledListener);
    web.window.addEventListener('dg-download-finished', _finishedListener);
  }

  void _startSlowTimer() {
    _slowNetworkTimer?.cancel();
    _slowNetworkTimer = Timer(const Duration(seconds: 12), () {
      if (mounted && currentView == 'loading') {
        setState(() => currentView = 'slow_network');
      }
    });
  }

  void _cancelSlowTimer() {
    _slowNetworkTimer?.cancel();
  }

  Future<void> _bootstrapPage() async {
    int? initialCategoryId;
    try {
      final uri = Uri.parse(web.window.location.href);
      final rawId = uri.queryParameters['categoryId'];
      if (rawId != null) {
        initialCategoryId = int.tryParse(rawId);
      }
    } catch (_) {}

    if (initialCategoryId != null) {
      setState(() => currentView = 'loading');
      _startSlowTimer();
    }

    final categories = await ApiService.fetchCategories();
    if (!mounted) return;

    setState(() {
      seriesList = categories;
      isLoadingSeries = false;
    });

    if (initialCategoryId != null && categories.isNotEmpty) {
      final matched = categories.where((c) => c.id == initialCategoryId).toList();
      if (matched.isNotEmpty) {
        await _selectSeries(matched.first);
        return;
      }
    }

    _cancelSlowTimer();
    if (currentView == 'loading') {
      setState(() => currentView = 'series_selection');
    }
  }

  Future<void> _selectSeries(CategoryModel series) async {
    final wasSeriesSelection = currentView == 'series_selection';

    setState(() {
      selectedSeries = series;
      selectedGrade = null;
      gradeList = [];
      booksList = [];
      statusMessage = null;
      popupMessage = null;
      currentView = 'loading';
    });
    _startSlowTimer();

    final classes = await ApiService.fetchClasses(series.id);
    if (!mounted) return;

    if (classes.isEmpty) {
      _cancelSlowTimer();
      if (wasSeriesSelection) {
        _pushHistoryView('library');
      }
      setState(() {
        gradeList = [];
        currentView = 'library';
      });
      return;
    }

    final firstGrade = classes.first;
    setState(() {
      gradeList = classes;
      selectedGrade = firstGrade;
    });

    await _loadBooksForGrade(
      series.id,
      firstGrade.id,
      pushHistory: wasSeriesSelection,
    );
  }

  Future<void> _loadBooksForGrade(
      int categoryId,
      int classId, {
        bool pushHistory = false,
      }) async {
    final books = await ApiService.fetchBooks(categoryId, classId);
    if (!mounted) return;

    _cancelSlowTimer();
    FavoriteManager.instance.syncBooksFromApi(
      books,
      seriesName: selectedSeries?.name ?? '',
    );

    if (pushHistory) {
      _pushHistoryView('library');
    }

    setState(() {
      booksList = books;
      currentView = 'library';
    });
  }

  Future<void> _onSeriesDropdownChanged(String rawId) async {
    final catId = int.tryParse(rawId);
    if (catId == null || selectedSeries?.id == catId) return;
    final matched = seriesList.where((s) => s.id == catId).toList();
    if (matched.isNotEmpty) {
      await _selectSeries(matched.first);
    }
  }

  Future<void> _onGradeDropdownChanged(String rawId) async {
    final gradeId = int.tryParse(rawId);
    if (gradeId == null || selectedSeries == null || selectedGrade?.id == gradeId) return;
    final matched = gradeList.where((g) => g.id == gradeId).toList();
    if (matched.isEmpty) return;

    setState(() {
      selectedGrade = matched.first;
      statusMessage = null;
      popupMessage = null;
      currentView = 'loading';
    });
    _startSlowTimer();

    await _loadBooksForGrade(selectedSeries!.id, matched.first.id);
  }

  void _changeTab(String tab) {
    setState(() {
      activeTab = tab;
      isSidebarOpen = false;
      statusMessage = null;
      popupMessage = null;
    });
  }

  List<CategoryModel> get _filteredSeries {
    if (seriesSearchQuery.trim().isEmpty) return seriesList;
    final q = seriesSearchQuery.toLowerCase().trim();
    return seriesList.where((s) => s.name.toLowerCase().contains(q)).toList();
  }

  List<BookModel> get _filteredBooks {
    if (bookSearchQuery.trim().isEmpty) return booksList;
    final q = bookSearchQuery.toLowerCase().trim();
    return booksList.where((b) => b.name.toLowerCase().contains(q)).toList();
  }

  String _resolveDownloadUrl(BookDetailModel detail) {
    if (activeTab == 'Flipbooks') {
      if (detail.flipbookPackage.isNotEmpty) return detail.flipbookPackage;
      if (detail.packageUrl.isNotEmpty) return detail.packageUrl;
      return '';
    } else if (activeTab == 'Animations') {
      if (detail.videoData.isNotEmpty) {
        return detail.videoData.first.videoUrl.trim();
      }
      return '';
    } else {
      if (detail.tgPackage.isNotEmpty) return detail.tgPackage;
      if (detail.packageUrl.isNotEmpty) return detail.packageUrl;
      return '';
    }
  }

  // Future<BookDetailModel?> _getOrFetchBookDetail(int bookId) async {
  //   if (_bookDetailsCache.containsKey(bookId)) {
  //     return _bookDetailsCache[bookId];
  //   }
  //
  //   if (_inFlightDetailRequests.containsKey(bookId)) {
  //     return _inFlightDetailRequests[bookId];
  //   }
  //
  //   setState(() {
  //     loadingBookActionId = bookId;
  //     statusMessage = null;
  //   });
  //
  //   final future = ApiService.fetchBookDetails(bookId);
  //   _inFlightDetailRequests[bookId] = future;
  //
  //   final detail = await future;
  //   _inFlightDetailRequests.remove(bookId);
  //
  //   if (!mounted) return null;
  //
  //   setState(() {
  //     loadingBookActionId = null;
  //     if (detail != null) {
  //       _bookDetailsCache[bookId] = detail;
  //     }
  //   });
  //
  //   return detail;
  // }

  Future<BookDetailModel?> _getOrFetchBookDetail(
      int bookId, {
        String actionType = 'primary',
      }) async {
    if (_bookDetailsCache.containsKey(bookId)) {
      return _bookDetailsCache[bookId];
    }

    if (_inFlightDetailRequests.containsKey(bookId)) {
      return _inFlightDetailRequests[bookId];
    }

    setState(() {
      loadingBookActionId = bookId;
      loadingBookActionType = actionType;
      statusMessage = null;
    });

    final future = ApiService.fetchBookDetails(bookId);
    _inFlightDetailRequests[bookId] = future;

    final detail = await future;
    _inFlightDetailRequests.remove(bookId);

    if (!mounted) return null;

    setState(() {
      loadingBookActionId = null;
      loadingBookActionType = null;
      if (detail != null) {
        _bookDetailsCache[bookId] = detail;
      }
    });

    return detail;
  }

  Future<void> _handlePrimaryAction(BookModel book) async {
    final detail = await _getOrFetchBookDetail(book.id);
    if (!mounted) return;

    if (detail == null) {
      setState(() => popupMessage = 'Unable to load "${book.name}". Please try again.');
      return;
    }

    if (kIsWeb && book.id > 0) {
      ApiService.trackUserActivity(contentId: book.id, contentType: 'book');
    }

    if (activeTab == 'Flipbooks') {
      final ebook = detail.ebookUrl.trim();
      if (ebook.isNotEmpty && kIsWeb) {
        web.window.open(ebook, '_blank');
      } else {
        setState(() => popupMessage = 'Flipbook is not available for "${book.name}".');
      }
    } else if (activeTab == 'Animations') {
      if (detail.videoData.isNotEmpty) {
        _pushHistoryView('video_player');
        setState(() {
          activePlayerBookDetail = detail;
          isWatchingVideo = true;
        });
      } else {
        setState(() => popupMessage = 'No animation videos available for "${book.name}".');
      }
    } else {
      final testUrl = detail.tgUrl.trim().isNotEmpty
          ? detail.tgUrl.trim()
          : detail.activityUrl.trim();
      if (testUrl.isNotEmpty && kIsWeb) {
        web.window.open(testUrl, '_blank');
      } else {
        setState(() => popupMessage = 'Quiz generator is not available for "${book.name}".');
      }
    }
  }

  // ===========================================================================
  // DOWNLOAD HANDLER (Animations -> Download Magic Modal | Others -> Package)
  // ===========================================================================
  // Future<void> _handleDownloadAction(BookModel book) async {
  //   if (activeTab == 'Animations') {
  //     await _openDownloadMagicModal(book);
  //     return;
  //   }
  //
  //   final detail = await _getOrFetchBookDetail(book.id);

  Future<void> _handleDownloadAction(BookModel book) async {
    if (activeTab == 'Animations') {
      await _openDownloadMagicModal(book);
      return;
    }

    final detail = await _getOrFetchBookDetail(book.id, actionType: 'download');

    if (!mounted) return;

    if (detail == null) {
      setState(() => popupMessage = 'Download is unavailable for "${book.name}".');
      return;
    }

    final downloadUrl = _resolveDownloadUrl(detail).trim();
    if (downloadUrl.isEmpty) {
      setState(() => popupMessage = 'Download package is not available for "${book.name}".');
      return;
    }

    _triggerSinglePackageDownload(downloadUrl, book.name);
  }

  void _triggerSinglePackageDownload(String url, String suggestedName) {
    if (!kIsWeb || url.isEmpty) return;
    final cleanName = suggestedName.replaceAll(RegExp(r'[^\w\s\-\.]'), '').trim();
    final uri = Uri.tryParse(url);
    final urlFileName = (uri != null && uri.pathSegments.isNotEmpty)
        ? uri.pathSegments.last
        : '';
    final finalFileName = urlFileName.contains('.')
        ? urlFileName
        : (cleanName.isNotEmpty ? '$cleanName.zip' : 'digigyan_package.zip');

    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = finalFileName
      ..style.display = 'none';
    web.document.body?.appendChild(anchor);
    anchor.click();
    anchor.remove();
  }

  Future<void> _openDownloadMagicModal(BookModel book) async {
    setState(() {
      isDownloadModalOpen = true;
      isGatheringVideos = true;
      isBatchDownloading = false;
      downloadModalBookTitle = book.name;
      batchVideoTasks = [];
      statusMessage = null;
      popupMessage = null;
    });

    final detail = await _getOrFetchBookDetail(book.id,actionType: 'download');
    if (!mounted) return;

    final videos = detail?.videoData ?? [];
    setState(() {
      isGatheringVideos = false;
      batchVideoTasks = videos
          .where((v) => v.videoUrl.trim().isNotEmpty)
          .map((v) => _BatchVideoTask(video: v))
          .toList();
    });
  }

  void _closeDownloadMagicModal() {
    if (isBatchDownloading) return;
    setState(() {
      isDownloadModalOpen = false;
      batchVideoTasks = [];
    });
  }

  String _buildSafeVideoFileName(String title, int index) {
    final sanitized = title
        .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final base = sanitized.isNotEmpty ? sanitized : 'Video_${index + 1}';
    return base.toLowerCase().endsWith('.mp4') ? base : '$base.mp4';
  }

  void _startDownloadAllVideos() {
    if (!kIsWeb || isBatchDownloading || batchVideoTasks.isEmpty) return;

    setState(() => isBatchDownloading = true);

    final payloadList = [];
    for (int i = 0; i < batchVideoTasks.length; i++) {
      final task = batchVideoTasks[i];
      final videoUrl = task.video.videoUrl.trim();
      final rawTitle = task.video.title.trim().isNotEmpty
          ? task.video.title.trim()
          : 'Chapter_${i + 1}';
      payloadList.add({
        'url': videoUrl,
        'fileName': _buildSafeVideoFileName(rawTitle, i),
      });
    }

    web.window.dispatchEvent(
      web.CustomEvent(
        'dg-start-batch',
        web.CustomEventInit(detail: jsonEncode(payloadList).toJS),
      ),
    );
  }

  void _handleSignOut() {
    setState(() => isProfileOpen = false);
    ApiService.clearSession();
    if (kIsWeb) {
      web.window.location.href = '/';
    }
  }

  @override
  Component build(BuildContext context) {
    if (isWatchingVideo && activePlayerBookDetail != null) {
      final book = activePlayerBookDetail!;
      final seriesName = book.category.name.isNotEmpty
          ? book.category.name
          : (selectedSeries?.name ?? '');

      return BookVideoPlayer(
        bookId: book.id,
        bookTitle: book.name,
        seriesName: seriesName,
        bookCoverUrl: book.icon,
        videos: book.videoData,
        onBack: () {
          if (kIsWeb) {
            web.window.history.back();
          } else {
            setState(() => isWatchingVideo = false);
          }
        },
      );
    }

    if (currentView == 'loading') {
      return div(classes: 'loading-full-screen', [
        div(classes: 'organizing-books-loader', [
          text('📚'),
        ]),
        RSText('Organizing...', style: NunitoStyle.f20_B.styleWith(color: RSColor.primary)),
      ]);
    }

    if (currentView == 'slow_network') {
      return div(classes: 'loading-full-screen', [
        span(attributes: {'style': 'font-size: 56px;'}, [text('🐌')]),
        RSText('Taking a bit long...', style: NunitoStyle.f22_B.styleWith(color: RSColor.cbtBlack)),
        button(
          type: ButtonType.button,
          classes: 'refresh-page-btn',
          events: {
            'click': (e) {
              if (selectedSeries != null) {
                _selectSeries(selectedSeries!);
              } else {
                _bootstrapPage();
              }
            },
          },
          [
            span(classes: 'material-symbols-outlined', [text('refresh')]),
            text('Refresh Page'),
          ],
        ),
      ]);
    }

    if (currentView == 'series_selection') {
      return _buildSeriesSelectionView(context);
    }

    return _buildLibraryView(context);
  }

  // ===========================================================================
  // VIEW 1: EXPLORE ALL SERIES GRID
  // ===========================================================================
  Component _buildSeriesSelectionView(BuildContext context) {
    final visibleSeries = _filteredSeries;

    return div(classes: 'series-page-wrapper', [
      header(classes: 'series-top-bar', [
        div(
          classes: 'logo-area',
          events: {'click': (e) => Router.of(context).push('/home')},
          [
            div(classes: 'top-logo-glass', [
              img(src: '/logos/web-studyville-logo.png', alt: 'Logo', classes: 'logo-img-small'),
            ]),
            div(classes: 'logo-text-col', [
              RSText('StudyVille', style: NunitoStyle.f22_B.styleWith(color: RSColor.white)),
              span(classes: 'logo-sub-tag', [text('MAGIC IN YOUR HANDS ✨')]),
            ]),
          ],
        ),
        div(classes: 'search-box-white', [
          span(classes: 'material-symbols-outlined', [text('search')]),
          input(
            type: InputType.text,
            classes: 'series-search-input',
            attributes: {
              'placeholder': 'Search series...',
              'value': seriesSearchQuery,
            },
            events: {
              'input': (e) => setState(() {
                seriesSearchQuery = (e.target as web.HTMLInputElement).value;
              }),
            },
          ),
        ]),
      ]),

      div(classes: 'series-content', [
        h1(classes: 'series-title', [text('Explore All Series ✨')]),
        RSText(
          'Pick a topic and start your journey!',
          style: NunitoStyle.f16_B.styleWith(color: RSColor.primary),
        ),

        if (isLoadingSeries)
          div(
            attributes: {'style': 'width: 100%; padding: 60px 0; text-align: center;'},
            [
              RSText('Loading series...', style: NunitoStyle.f18_B.styleWith(color: RSColor.primary)),
            ],
          )
        else
          div(
            classes: 'series-grid',
            visibleSeries.asMap().entries.map((entry) {
              final idx = entry.key;
              final series = entry.value;
              final themeClass = _cardThemes[idx % _cardThemes.length];
              return _buildSeriesCard(series, themeClass, idx);
            }).toList(),
          ),
      ]),
    ]);
  }

  Component _buildSeriesCard(CategoryModel series, String themeClass, int index) {
    final imgUrl = series.icon.trim();
    final hasLogo = imgUrl.isNotEmpty;
    final initial = series.name.isNotEmpty ? series.name[0].toUpperCase() : 'S';

    return div(
      classes: 'series-card $themeClass',
      attributes: {'style': 'animation-delay: ${index * 45}ms;'},
      events: {'click': (e) => _selectSeries(series)},
      [
        div(classes: 'series-card-dashed', [
          div(classes: 'series-card-inner', [
            if (hasLogo)
              img(
                src: imgUrl,
                alt: series.name,
                classes: 'series-card-img',
              )
            else
              div(classes: 'series-logo-placeholder', [text(initial)]),
          ]),
          div(classes: 'series-card-label', [text(series.name)]),
        ]),
      ],
    );
  }

  // ===========================================================================
  // VIEW 2: MAIN LIBRARY VIEW
  // ===========================================================================
  Component _buildLibraryView(BuildContext context) {
    final visibleBooks = _filteredBooks;

    return div(classes: 'all-content-wrapper', [
      if (isSidebarOpen)
        div(
          classes: 'sidebar-backdrop',
          events: {'click': (e) => setState(() => isSidebarOpen = false)},
          [],
        ),

      aside(classes: 'main-sidebar ${isSidebarOpen ? 'sidebar-open' : ''}', [
        div(
          classes: 'sidebar-brand',
          events: {
            'click': (e) {
              if (kIsWeb) {
                web.window.history.back();
              } else {
                setState(() => currentView = 'series_selection');
              }
            },
          },
          [
            div(classes: 'sidebar-icon-box-lg', [
              img(src: '/logos/web-studyville-logo.png', alt: 'StudyVille', classes: 'sidebar-logo-img'),
            ]),
            div(classes: 'sidebar-brand-title', [text('StudyVille')]),
            div(classes: 'sidebar-brand-sub', [text('MAGIC LIBRARY ✨')]),
          ],
        ),
        div(classes: 'sidebar-nav', [
          _buildNavTab('Flipbooks', 'menu_book'),
          _buildNavTab('Animations', 'movie'),
          _buildNavTab('Test', 'quiz'),
        ]),
      ]),

      div(classes: 'right-content-area', [
        header(classes: 'mobile-top-bar', [
          div(classes: 'mobile-bar-left', [
            button(
              type: ButtonType.button,
              classes: 'hamburger-btn',
              events: {'click': (e) => setState(() => isSidebarOpen = !isSidebarOpen)},
              [span(classes: 'material-symbols-outlined', [text('menu')])],
            ),
            RSText('StudyVille', style: NunitoStyle.f20_B.styleWith(color: RSColor.white)),
          ]),
          button(
            type: ButtonType.button,
            classes: 'avatar-pill-btn',
            events: {'click': (e) => Router.of(context).push('/home')},
            [
              span(classes: 'avatar-circle-u', [text('U')]),
            ],
          ),
        ]),

        div(classes: 'top-header-shell', [
          div(classes: 'breadcrumb-pills-row', [
            select(
              classes: 'series-pill-select',
              events: {
                'change': (e) => _onSeriesDropdownChanged((e.target as web.HTMLSelectElement).value),
              },
              seriesList
                  .map((s) => option(
                value: '${s.id}',
                selected: selectedSeries?.id == s.id,
                [text('📚 Series: ${s.name}')],
              ))
                  .toList(),
            ),
            select(
              classes: 'grade-pill-select',
              events: {
                'change': (e) => _onGradeDropdownChanged((e.target as web.HTMLSelectElement).value),
              },
              gradeList
                  .map((g) => option(
                value: '${g.id}',
                selected: selectedGrade?.id == g.id,
                [text(g.name)],
              ))
                  .toList(),
            ),
          ]),

          div(classes: 'top-header-bar', [
            div(classes: 'header-greeting', [
              h2(classes: 'greeting-text', [
                text('Hi, Guest! '),
                span([text('👑')]),
              ]),
              p(classes: 'greeting-sub', [
                text('Ready to build some brilliant minds today?'),
              ]),
            ]),

            div(classes: 'header-actions', [
              select(
                classes: 'grade-dropdown',
                events: {
                  'change': (e) => _onGradeDropdownChanged((e.target as web.HTMLSelectElement).value),
                },
                gradeList
                    .map((g) => option(
                  value: '${g.id}',
                  selected: selectedGrade?.id == g.id,
                  [text(g.name)],
                ))
                    .toList(),
              ),

              div(classes: 'search-box-grey', [
                span(classes: 'material-symbols-outlined', [text('search')]),
                input(
                  type: InputType.text,
                  classes: 'search-input-ac',
                  attributes: {
                    'placeholder': 'Find magic...',
                    'value': bookSearchQuery,
                  },
                  events: {
                    'input': (e) => setState(() {
                      bookSearchQuery = (e.target as web.HTMLInputElement).value;
                    }),
                  },
                ),
              ]),

              div(classes: 'profile-wrapper-ac', [
                button(
                  type: ButtonType.button,
                  classes: 'avatar-pill-btn',
                  events: {'click': (e) => setState(() => isProfileOpen = !isProfileOpen)},
                  [
                    span(classes: 'avatar-circle-u', [text('U')]),
                    span(
                      classes: 'material-symbols-outlined',
                      attributes: {'style': 'font-size: 18px; color: #1E293B;'},
                      [text(isProfileOpen ? 'keyboard_arrow_up' : 'keyboard_arrow_down')],
                    ),
                  ],
                ),
                if (isProfileOpen)
                  div(classes: 'dropdown-menu-ac', [
                    RSText('SECRET MENU 🤫', style: NunitoStyle.f10_B.styleWith(color: RSColor.cbtGrey)),
                    div(classes: 'spacer-10', []),
                    div(
                      classes: 'dropdown-item-ac',
                      events: {
                        'click': (e) {
                          setState(() => isProfileOpen = false);
                          Router.of(context).push('/home');
                        },
                      },
                      [
                        span(classes: 'material-symbols-outlined', [text('home')]),
                        text('Home'),
                      ],
                    ),
                    div(classes: 'dropdown-item-ac', [
                      span(classes: 'material-symbols-outlined', [text('description')]),
                      text('Terms'),
                    ]),
                    div(classes: 'dropdown-item-ac', [
                      span(classes: 'material-symbols-outlined', [text('privacy_tip')]),
                      text('Privacy'),
                    ]),
                    div(classes: 'dropdown-item-ac', [
                      span(classes: 'material-symbols-outlined', [text('help')]),
                      text('Help'),
                    ]),
                    div(classes: 'dropdown-divider-ac', []),
                    div(
                      classes: 'dropdown-item-ac text-red',
                      events: {'click': (e) => _handleSignOut()},
                      [
                        span(classes: 'material-symbols-outlined', [text('logout')]),
                        text('Sign Out'),
                      ],
                    ),
                  ]),
              ]),
            ]),
          ]),
        ]),

        div(classes: 'content-scroll-area', [
          if (statusMessage != null)
            div(classes: 'ac-status-banner', [
              text(statusMessage!),
              button(
                type: ButtonType.button,
                attributes: {
                  'style': 'background: transparent; border: none; font-weight: 900; cursor: pointer; color: #B91C1C;',
                },
                events: {'click': (e) => setState(() => statusMessage = null)},
                [text('✕')],
              ),
            ]),

          if (visibleBooks.isEmpty)
            div(
              attributes: {'style': 'text-align: center; padding: 60px 20px;'},
              [
                RSText('No books found for this class.', style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtGrey)),
              ],
            )
          else
            div(
              classes: 'library-grid',
              visibleBooks.asMap().entries.map((entry) {
                return _buildContentCard(entry.value, entry.key);
              }).toList(),
            ),
        ]),
      ]),

      if (isDownloadModalOpen) _buildDownloadMagicModal(),

      if (popupMessage != null)
        div(
          classes: 'dm-modal-overlay',
          events: {'click': (e) => setState(() => popupMessage = null)},
          [
            div(
              classes: 'dm-modal-card',
              attributes: {'style': 'max-width: 22rem; text-align: center; align-items: center;'},
              events: {'click': (e) => e.stopPropagation()},
              [
                span(attributes: {'style': 'font-size: 2.5rem;'}, [text('📦')]),
                h3(classes: 'dm-modal-title', [text('Not Available')]),
                p(
                  attributes: {'style': 'margin: 0; font-size: 0.9rem; font-weight: 700; color: #64748B;'},
                  [text(popupMessage!)],
                ),
                button(
                  type: ButtonType.button,
                  classes: 'dm-action-btn',
                  events: {'click': (e) => setState(() => popupMessage = null)},
                  [text('Okay 👍')],
                ),
              ],
            ),
          ],
        ),
    ]);
  }

  // ===========================================================================
  // DOWNLOAD MAGIC MODAL
  // ===========================================================================
  Component _buildDownloadMagicModal() {
    final totalCount = batchVideoTasks.length;
    final doneCount = batchVideoTasks.where((t) => t.status == 'done').length;
    final allCompleted = totalCount > 0 && doneCount == totalCount;
    final overallPercent = totalCount == 0
        ? 0
        : (batchVideoTasks.fold<int>(0, (sum, t) => sum + t.progress) / totalCount).round();

    return div(
      classes: 'dm-modal-overlay',
      events: {'click': (e) => _closeDownloadMagicModal()},
      [
        div(
          classes: 'dm-modal-card',
          events: {'click': (e) => e.stopPropagation()},
          [
            div(classes: 'dm-modal-header', [
              h3(classes: 'dm-modal-title', [text('Download Magic')]),
              if (!isBatchDownloading)
                button(
                  type: ButtonType.button,
                  classes: 'dm-close-btn',
                  events: {'click': (e) => _closeDownloadMagicModal()},
                  [text('✕')],
                ),
            ]),

            if (isGatheringVideos)
              div(classes: 'dm-gathering-box', [
                div(classes: 'dm-spinner', []),
                RSText(
                  'Gathering videos...',
                  style: NunitoStyle.f16_B.styleWith(color: RSColor.cbtGrey),
                ),
              ])
            else if (batchVideoTasks.isEmpty)
              div(classes: 'dm-gathering-box', [
                span(attributes: {'style': 'font-size: 38px;'}, [text('🎬')]),
                RSText(
                  'No animation videos found for "$downloadModalBookTitle".',
                  style: NunitoStyle.f16_B.styleWith(color: RSColor.cbtGrey),
                ),
              ])
            else ...[
                if (isBatchDownloading || doneCount > 0)
                  div(classes: 'dm-overall-bar-wrap', [
                    div(classes: 'dm-overall-top', [
                      text('Downloaded $doneCount of $totalCount videos'),
                      text('$overallPercent%'),
                    ]),
                    div(classes: 'dm-overall-track', [
                      div(
                        classes: 'dm-overall-fill',
                        attributes: {'style': 'width: $overallPercent%;'},
                        [],
                      ),
                    ]),
                  ]),

                div(
                  classes: 'dm-video-list',
                  batchVideoTasks.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final task = entry.value;
                    final titleText = task.video.title.trim().isNotEmpty
                        ? task.video.title.trim()
                        : '$downloadModalBookTitle - Part ${idx + 1}';

                    String rowStateClass = '';
                    if (task.status == 'downloading') rowStateClass = 'is-downloading';
                    if (task.status == 'done') rowStateClass = 'is-done';

                    return div(classes: 'dm-video-row $rowStateClass', [
                      div(classes: 'dm-video-row-main', [
                        div(classes: 'dm-video-left', [
                          span(classes: 'dm-video-icon', [
                            text(task.status == 'done' ? '✅' : '🎬'),
                          ]),
                          span(classes: 'dm-video-title', [text(titleText)]),
                        ]),
                        if (task.status == 'wait')
                          span(classes: 'dm-status-wait', [text('Wait')])
                        else if (task.status == 'downloading')
                          span(classes: 'dm-status-progress', [text('${task.progress}%')])
                        else if (task.status == 'done')
                            span(classes: 'dm-status-done', [text('Done ✓')])
                          else
                            span(classes: 'dm-status-error', [text('Failed')]),
                      ]),

                      if (task.status == 'downloading')
                        div(classes: 'dm-item-progress-track', [
                          div(
                            classes: 'dm-item-progress-fill',
                            attributes: {'style': 'width: ${task.progress}%;'},
                            [],
                          ),
                        ]),
                    ]);
                  }).toList(),
                ),

                button(
                  type: ButtonType.button,
                  classes: 'dm-action-btn ${allCompleted ? 'is-complete' : ''}',
                  attributes: isBatchDownloading ? {'disabled': 'true'} : null,
                  events: {
                    'click': (e) {
                      if (allCompleted) {
                        _closeDownloadMagicModal();
                      } else {
                        _startDownloadAllVideos();
                      }
                    },
                  },
                  [
                    if (isBatchDownloading)
                      text('Downloading Magic... ✨ ($overallPercent%)')
                    else if (allCompleted)
                      text('All Downloaded ✓')
                    else
                      text('Download All 🚀'),
                  ],
                ),
              ],
          ],
        ),
      ],
    );
  }

  Component _buildNavTab(String title, String icon) {
    final isActive = activeTab == title;
    return button(
      type: ButtonType.button,
      classes: 'nav-tab ${isActive ? 'active-tab' : ''}',
      events: {'click': (e) => _changeTab(title)},
      [
        span(classes: 'material-symbols-outlined nav-icon-badge', [text(icon)]),
        span(classes: 'nav-tab-label', [text(title)]),
      ],
    );
  }

  // Component _buildContentCard(BookModel book, int index) {
  //   final isBusy = loadingBookActionId == book.id;
  //   String displayTitle = book.name;

  Component _buildContentCard(BookModel book, int index) {
    final isPrimaryBusy =
        loadingBookActionId == book.id && loadingBookActionType == 'primary';
    final isDownloadBusy =
        loadingBookActionId == book.id && loadingBookActionType == 'download';

    String displayTitle = book.name;

    String primaryBtnText = 'View 👀';
    String primaryBtnClass = 'btn-view-outline';

    if (activeTab == 'Animations') {
      displayTitle = '${book.name} - Toon';
      primaryBtnText = 'Watch 🍿';
      primaryBtnClass = 'btn-watch-red';
    } else if (activeTab == 'Test') {
      displayTitle = '${book.name} Quiz';
      primaryBtnText = 'Generate ✨';
      primaryBtnClass = 'btn-generate-green';
    }

    return div(
      classes: 'lib-card',
      attributes: {'style': 'animation-delay: ${index * 45}ms;'},
      [
        div(classes: 'lib-card-thumb', [
          if (book.url.trim().isNotEmpty)
            img(
              src: book.url.trim(),
              alt: book.name,
              classes: 'lib-card-cover-img',
            )
          else
            div(classes: 'lib-card-empty-cover', [
              div(classes: 'lib-empty-book-box', [
                span(
                  classes: 'material-symbols-outlined',
                  attributes: {'style': 'font-size: 36px;'},
                  [text('auto_stories')],
                ),
              ]),
            ]),
          span(classes: 'lib-type-pill', [text('book')]),
        ]),

        div(classes: 'lib-card-info', [
          h3(classes: 'lib-card-title', [text(displayTitle)]),
        ]),



        div(classes: 'lib-card-actions', [
          button(
            type: ButtonType.button,
            classes: 'lib-btn $primaryBtnClass',
            attributes: isPrimaryBusy ? {'disabled': 'true'} : null,
            events: {'click': (e) => _handlePrimaryAction(book)},
            [text(isPrimaryBusy ? 'Opening...' : primaryBtnText)],
          ),
          button(
            type: ButtonType.button,
            classes: 'lib-btn btn-download-active',
            attributes: isDownloadBusy ? {'disabled': 'true'} : null,
            events: {'click': (e) => _handleDownloadAction(book)},
            [text(isDownloadBusy ? 'Checking...' : 'Download 📥')],
          ),
        ]),
      ],
    );
  }
}