


import 'package:jaspr/dom.dart' hide Color;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';
import 'package:universal_web/web.dart' as web;

import '../constants/rs_color.dart';
import '../models/category_model.dart';
import '../models/favorite_model.dart';
import '../models/manual_models.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/favorite_manager.dart';
import '../widgets/book_video_player.dart';
import '../widgets/style/rs_style.dart';
import '../widgets/style/rs_t_i_b.dart';

@client
class ManualSelectPage extends StatefulComponent {
  const ManualSelectPage({Key? key}) : super(key: key);

  @override
  State<ManualSelectPage> createState() => _ManualSelectPageState();
}

class _ManualSelectPageState extends State<ManualSelectPage> {
  String currentView = 'initial';
  bool isWatchingVideo = false;

  List<CategoryModel> seriesList = [];
  List<ClassModel> gradeList = [];
  List<BookModel> booksList = [];
  BookDetailModel? selectedBookDetail;

  CategoryModel? activeSeries;
  ClassModel? activeGrade;
  String searchQuery = '';

  bool isLoadingSeries = true;
  bool isLoadingGrades = false;

  @override
  void initState() {
    super.initState();
    FavoriteManager.instance.addListener(_onFavoriteChanged);
    if (kIsWeb) {
      _loadInitialSeries();
    }
  }

  @override
  void dispose() {
    FavoriteManager.instance.removeListener(_onFavoriteChanged);
    super.dispose();
  }

  void _onFavoriteChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadInitialSeries() async {
    if (!kIsWeb) return;
    try {
      final categories = await ApiService.fetchCategories();
      if (!mounted) return;
      setState(() {
        seriesList = categories;
        isLoadingSeries = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingSeries = false);
    }
  }

  Future<void> _selectSeries(CategoryModel series) async {
    if (activeSeries?.id == series.id && gradeList.isNotEmpty) return;

    setState(() {
      activeSeries = series;
      activeGrade = null;
      gradeList = [];
      booksList = [];
      selectedBookDetail = null;
      isWatchingVideo = false;
      currentView = 'initial';
      isLoadingGrades = true;
    });

    try {
      final classes = await ApiService.fetchClasses(series.id);
      if (!mounted) return;
      setState(() {
        gradeList = classes;
        isLoadingGrades = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingGrades = false);
    }
  }

  Future<void> _selectGrade(ClassModel grade) async {
    if (activeSeries == null) return;

    setState(() {
      activeGrade = grade;
      selectedBookDetail = null;
      isWatchingVideo = false;
      currentView = 'loading_library';
    });

    try {
      final books = await ApiService.fetchBooks(activeSeries!.id, grade.id);
      if (!mounted) return;

      FavoriteManager.instance.syncBooksFromApi(
        books,
        seriesName: activeSeries?.name ?? '',
      );

      setState(() {
        booksList = books;
        currentView = 'books_grid';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        booksList = [];
        currentView = 'books_grid';
      });
    }
  }

  Future<void> _openBookDetails(int bookId) async {
    setState(() {
      isWatchingVideo = false;
      currentView = 'loading_book';
    });

    try {
      final details = await ApiService.fetchBookDetails(bookId);
      if (!mounted) return;

      if (details != null) {
        setState(() {
          selectedBookDetail = details;
          currentView = 'book_details';
        });

        if (kIsWeb && bookId > 0) {
          ApiService.trackUserActivity(
            contentId: bookId,
            contentType: 'book',
          );
        }
      } else {
        setState(() => currentView = 'books_grid');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => currentView = 'books_grid');
    }
  }

  void _goBackToLibrary() {
    setState(() {
      isWatchingVideo = false;
      currentView = 'books_grid';
    });
  }

  void _navigateBackToHome(BuildContext context) {
    try {
      Router.of(context).push(AppRoutes.home);
    } catch (_) {
      if (kIsWeb) {
        web.window.location.href = AppRoutes.home;
      }
    }
  }

  Future<void> _toggleBookFavorite(BookModel book) async {
    final favItem = FavoriteItemModel(
      id: book.id,
      contentType: FavoriteContentType.book,
      title: book.name,
      subtitle: activeSeries?.name ?? '',
      thumbnailUrl: book.url,
      mediaUrl: book.url,
      parentBookId: book.id,
    );

    await FavoriteManager.instance.toggleFavorite(favItem);
  }

  List<CategoryModel> get _filteredSeries {
    if (searchQuery.trim().isEmpty) return seriesList;
    final query = searchQuery.toLowerCase().trim();
    return seriesList.where((s) => s.name.toLowerCase().contains(query)).toList();
  }

  @override
  Component build(BuildContext context) {
    if (isWatchingVideo && selectedBookDetail != null) {
      final book = selectedBookDetail!;
      final resolvedSeries = book.category.name.isNotEmpty
          ? book.category.name
          : (activeSeries?.name ?? '');

      return BookVideoPlayer(
        bookId: book.id,
        bookTitle: book.name,
        seriesName: resolvedSeries,
        bookCoverUrl: book.icon,
        videos: book.videoData,
        onBack: () {
          setState(() => isWatchingVideo = false);
        },
      );
    }

    if (currentView == 'loading_book') {
      return div(classes: 'loading-screen', [
        span(classes: 'ufo-icon', [text('🛸')]),
        div(classes: 'spacer-20', []),
        RSText(
          'Beaming up your book...',
          style: NunitoStyle.f20_B.styleWith(color: RSColor.primary),
        ),
      ]);
    }

    if (currentView == 'book_details' && selectedBookDetail != null) {
      return _buildBookDetailsView(selectedBookDetail!);
    }

    return _buildLibrarySelectionView(context);
  }

  Component _buildBookDetailsView(BookDetailModel book) {
    final hasVideos = book.videoData.isNotEmpty;
    final ebookUrl = book.ebookUrl.trim();
    final activityUrl = book.activityUrl.trim();
    final tgUrl = book.tgUrl.trim();
    final seriesLabel = book.category.name.isNotEmpty
        ? book.category.name
        : (activeSeries?.name ?? '');

    return div(classes: 'manual-select-wrapper', [
      div(classes: 'details-header', [
        button(
          type: ButtonType.button,
          classes: 'back-btn btn-3d',
          events: {
            'click': (e) {
              e.preventDefault();
              e.stopPropagation();
              _goBackToLibrary();
            },
          },
          [
            span(classes: 'material-symbols-outlined back-btn-icon', [text('arrow_back')]),
            span([text('Back to Selection')]),
          ],
        ),
      ]),

      div(classes: 'details-content-grid', [
        div(classes: 'left-panel card-3d-static', [
          div(
            classes: 'book-cover-large',
            attributes: {
              'style': book.icon.isNotEmpty
                  ? 'background-image: url("${book.icon}"); background-size: cover; background-position: center;'
                  : '',
            },
            [],
          ),
          div(classes: 'spacer-20', []),
          div(classes: 'details-book-title', [
            RSText(book.name, style: NunitoStyle.f22_B.styleWith(color: RSColor.cbtBlack)),
          ]),
          if (seriesLabel.isNotEmpty)
            div(classes: 'details-series-subtitle', [
              RSText(seriesLabel, style: NunitoStyle.f14_B.styleWith(color: RSColor.cbtGrey)),
            ]),
        ]),

        div(classes: 'right-panel card-3d-static', [
          div(classes: 'resource-header', [
            RSText('Learning Resources 🚀', style: NunitoStyle.f24_B.styleWith(color: RSColor.cbtBlack)),
            RSText(
              'Choose your adventure and start learning!',
              style: NunitoStyle.f16_S.styleWith(color: RSColor.cbtGrey),
            ),
          ]),

          div(classes: 'resource-buttons-grid', [
            _buildVideoActionBtn(
              title: 'Watch Video',
              icon: 'movie',
              colorClass: 'btn-resource-red',
              delayIndex: 0,
              isActive: hasVideos,
              onClick: () {
                if (hasVideos) {
                  setState(() => isWatchingVideo = true);
                }
              },
            ),
            _buildExternalLinkBtn(
              title: 'Flipbook',
              icon: 'menu_book',
              colorClass: 'btn-resource-blue',
              delayIndex: 1,
              isActive: ebookUrl.isNotEmpty,
              url: ebookUrl,
            ),
            _buildExternalLinkBtn(
              title: 'Self Evaluate',
              icon: 'quiz',
              colorClass: 'btn-resource-green',
              delayIndex: 2,
              isActive: activityUrl.isNotEmpty,
              url: activityUrl,
            ),
            _buildExternalLinkBtn(
              title: 'Task Generator',
              icon: 'assignment',
              colorClass: 'btn-resource-amber',
              delayIndex: 3,
              isActive: tgUrl.isNotEmpty,
              url: tgUrl,
            ),
          ]),
        ]),
      ]),
    ]);
  }

  Component _buildLibrarySelectionView(BuildContext context) {
    final visibleSeries = _filteredSeries;

    return div(classes: 'library-wrapper', [
      div(classes: 'library-header', [
        div(classes: 'library-header-left', [
          button(
            type: ButtonType.button,
            classes: 'icon-btn',
            attributes: {'aria-label': 'Back to Home'},
            events: {
              'click': (e) {
                e.preventDefault();
                e.stopPropagation();
                _navigateBackToHome(context);
              },
            },
            [span(classes: 'material-symbols-outlined', [text('arrow_back')])],
          ),
          RSText('Setup Workshop 🪄', style: NunitoStyle.f20_B.styleWith(color: RSColor.white)),
        ]),

        if (activeSeries != null)
          div(classes: 'active-series-header-pill', [
            text(activeSeries!.name),
          ]),
      ]),

      div(classes: 'library-layout', [
        div(classes: 'library-sidebar', [
          div(classes: 'search-bar', [
            span(classes: 'material-symbols-outlined', [text('search')]),
            input(
              type: InputType.text,
              classes: 'library-search-input',
              attributes: {
                'placeholder': 'Search magic...',
                'value': searchQuery,
              },
              events: {
                'input': (e) => setState(() {
                  searchQuery = (e.target as web.HTMLInputElement).value;
                }),
              },
            ),
          ]),

          div(classes: 'sidebar-section', [
            RSText('SERIES SHELF', style: NunitoStyle.f12_B.styleWith(color: RSColor.cbtGrey)),
            if (isLoadingSeries)
              div(classes: 'spacer-10', [text('Loading series...')])
            else if (visibleSeries.isEmpty)
              div(classes: 'spacer-10', [text('No series found')])
            else
              ul(
                classes: 'sidebar-list',
                visibleSeries.map((series) => _buildSidebarItem(
                  title: series.name,
                  isActive: activeSeries?.id == series.id,
                  onClick: () => _selectSeries(series),
                )).toList(),
              ),
          ]),

          if (activeSeries != null)
            div(classes: 'sidebar-section', [
              RSText('GRADE', style: NunitoStyle.f12_B.styleWith(color: RSColor.cbtGrey)),
              if (isLoadingGrades)
                div(classes: 'spacer-10', [text('Loading grades...')])
              else if (gradeList.isEmpty)
                div(classes: 'spacer-10', [text('No grades available')])
              else
                div(
                  classes: 'grades-grid',
                  gradeList.map((grade) => button(
                    type: ButtonType.button,
                    classes: 'grade-btn ${activeGrade?.id == grade.id ? 'active-grade' : ''}',
                    events: {
                      'click': (e) {
                        e.preventDefault();
                        _selectGrade(grade);
                      },
                    },
                    [text(grade.name)],
                  )).toList(),
                ),
            ]),
        ]),

        div(classes: 'library-main-content', [
          if (currentView == 'initial')
            div(classes: 'empty-state', [
              span(classes: 'material-symbols-outlined icon-large', [text('search_off')]),
              RSText(
                'SELECT SERIES & GRADE TO FILL THE SHELF',
                style: NunitoStyle.f16_B.styleWith(color: RSColor.cbtGrey),
              ),
            ])
          else if (currentView == 'loading_library')
            div(classes: 'empty-state', [
              div(classes: 'spinner-purple', []),
              RSText(
                'UNCOVERING LIBRARY...',
                style: NunitoStyle.f16_B.styleWith(color: RSColor.primary),
              ),
            ])
          else if (currentView == 'books_grid')
              if (booksList.isEmpty)
                div(classes: 'empty-state', [
                  span(classes: 'material-symbols-outlined icon-large', [text('auto_stories')]),
                  RSText(
                    'No books found for this grade.',
                    style: NunitoStyle.f16_B.styleWith(color: RSColor.cbtGrey),
                  ),
                ])
              else
                div(
                  classes: 'books-grid',
                  booksList.asMap().entries.map((entry) {
                    return _buildBookCard(entry.value, entry.key);
                  }).toList(),
                ),
        ]),
      ]),
    ]);
  }

  Component _buildSidebarItem({
    required String title,
    required bool isActive,
    required VoidCallback onClick,
  }) {
    return li(
      classes: 'sidebar-item ${isActive ? 'active-item' : ''}',
      events: {
        'click': (e) {
          e.stopPropagation();
          onClick();
        },
      },
      [
        div(classes: 'sidebar-item-left', [
          span(classes: 'sidebar-emoji-badge', [text(isActive ? '📖' : '📘')]),
          span(classes: 'sidebar-item-text', [text(title)]),
        ]),
        if (isActive)
          span(classes: 'sidebar-active-sparkle', [text('✨')]),
      ],
    );
  }

  Component _buildBookCard(BookModel book, int index) {
    final isFav = FavoriteManager.instance.isFavorite(FavoriteContentType.book, book.id);
    final delayMs = (index * 45).clamp(0, 500);

    return div(
      classes: 'book-card',
      attributes: {'style': 'animation-delay: ${delayMs}ms;'},
      events: {
        'click': (e) => _openBookDetails(book.id),
      },
      [
        div(classes: 'book-thumbnail', [
          if (book.url.isNotEmpty)
            img(
              src: book.url,
              alt: book.name,
              classes: 'book-cover-img',
            ),
          div(
            classes: 'fav-badge',
            events: {
              'click': (e) {
                e.stopPropagation();
                _toggleBookFavorite(book);
              },
            },
            [text(isFav ? '❤️' : '🤍')],
          ),
        ]),
        div(classes: 'book-card-title', [
          RSText(book.name, style: NunitoStyle.f16_B.styleWith(color: RSColor.cbtBlack)),
        ]),
        button(
          type: ButtonType.button,
          classes: 'explore-btn',
          events: {
            'click': (e) {
              e.preventDefault();
              e.stopPropagation();
              _openBookDetails(book.id);
            },
          },
          [
            span(classes: 'material-symbols-outlined icon-small explore-rocket', [
              text('rocket_launch'),
            ]),
            text(' EXPLORE'),
          ],
        ),
      ],
    );
  }

  Component _buildVideoActionBtn({
    required String title,
    required String icon,
    required String colorClass,
    required int delayIndex,
    required bool isActive,
    required VoidCallback onClick,
  }) {
    return button(
      type: ButtonType.button,
      classes: 'resource-btn $colorClass ${isActive ? 'btn-interactive' : 'btn-disabled'}',
      attributes: {'style': 'animation-delay: ${delayIndex * 90}ms;'},
      events: isActive
          ? {
        'click': (e) {
          e.preventDefault();
          e.stopPropagation();
          onClick();
        },
      }
          : null,
      [
        div(classes: 'resource-icon-circle', [
          span(classes: 'material-symbols-outlined btn-icon', [text(icon)]),
        ]),
        span(classes: 'resource-btn-label', [text(title)]),
      ],
    );
  }

  Component _buildExternalLinkBtn({
    required String title,
    required String icon,
    required String colorClass,
    required int delayIndex,
    required bool isActive,
    required String url,
  }) {
    if (isActive && url.isNotEmpty) {
      return a(
        href: url,
        classes: 'resource-btn $colorClass btn-interactive',
        attributes: {
          'target': '_blank',
          'rel': 'noopener noreferrer',
          'style': 'text-decoration: none; animation-delay: ${delayIndex * 90}ms;',
        },
        [
          div(classes: 'resource-icon-circle', [
            span(classes: 'material-symbols-outlined btn-icon', [text(icon)]),
          ]),
          span(classes: 'resource-btn-label', [text(title)]),
        ],
      );
    }

    return button(
      type: ButtonType.button,
      classes: 'resource-btn $colorClass btn-disabled',
      attributes: {'style': 'animation-delay: ${delayIndex * 90}ms;'},
      [
        div(classes: 'resource-icon-circle', [
          span(classes: 'material-symbols-outlined btn-icon', [text(icon)]),
        ]),
        span(classes: 'resource-btn-label', [text(title)]),
      ],
    );
  }
}