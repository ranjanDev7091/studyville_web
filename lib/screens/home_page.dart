
// import 'package:jaspr/dom.dart' hide Color;
// import 'package:jaspr/jaspr.dart';
//
// import '../constants/rs_color.dart';
// import '../models/favorite_model.dart';
// import '../models/manual_models.dart';
// import '../models/recent_track_model.dart';
// import '../routes/app_routes.dart';
// import '../services/api_service.dart';
// import '../services/favorite_manager.dart';
// import '../widgets/book_video_player.dart';
// import '../widgets/style/rs_style.dart';
// import '../widgets/style/rs_t_i_b.dart';
// import 'package:universal_web/web.dart' as web;
//
// @client
// class HomePage extends StatefulComponent {
//   const HomePage({super.key});
//
//   @override
//   State<HomePage> createState() => _HomePageState();
// }
//
// class _HomePageState extends State<HomePage> {
//   String activeTab = 'Favorites';
//   String contentType = 'Books';
//   bool isMenuOpen = false;
//   bool isLoading = false;
//
//   // Recent Track API Data & Cache Flags
//   List<RecentTrackItemModel> recentBooks = [];
//   List<RecentTrackItemModel> recentVideos = [];
//   bool hasLoadedRecentBooks = false;
//   bool hasLoadedRecentVideos = false;
//
//   // Quick Book Resource Modal & Video Player States
//   BookDetailModel? activeRecentBookDetail;
//   bool isFetchingBookDetail = false;
//   bool isWatchingVideo = false;
//   List<VideoDataModel> activeVideoPlaylist = [];
//   int activeVideoStartIndex = 0;
//   String activePlayerTitle = '';
//   String activePlayerSeries = '';
//   String activePlayerCover = '';
//   int activePlayerBookId = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     FavoriteManager.instance.addListener(_onFavoriteUpdated);
//     if (kIsWeb) {
//       _loadFavoriteDataForCurrentType();
//     }
//   }
//
//   @override
//   void dispose() {
//     FavoriteManager.instance.removeListener(_onFavoriteUpdated);
//     super.dispose();
//   }
//
//   void _onFavoriteUpdated() {
//     if (mounted) setState(() {});
//   }
//
//   // Top Tab Switch ('Favorites' vs 'RecentlyRead')
//   Future<void> _switchTopTab(String tab) async {
//     setState(() => activeTab = tab);
//     if (!kIsWeb) return;
//
//     if (tab == 'Favorites') {
//       await _loadFavoriteDataForCurrentType();
//     } else if (tab == 'RecentlyRead') {
//       await _loadRecentDataForCurrentType();
//     }
//   }
//
//   // Bottom Toggle Switch ('Books' vs 'Animations')
//   Future<void> _switchContent(String type) async {
//     if (contentType == type) return;
//     setState(() => contentType = type);
//     if (!kIsWeb) return;
//
//     if (activeTab == 'Favorites') {
//       await _loadFavoriteDataForCurrentType();
//     } else {
//       await _loadRecentDataForCurrentType();
//     }
//   }
//
//   // 1. Fetch Favorites from API (content-api/favorite-data)
//   Future<void> _loadFavoriteDataForCurrentType() async {
//     if (!kIsWeb) return;
//     setState(() => isLoading = true);
//
//     final isBook = contentType == 'Books';
//     final apiType = isBook ? 'book' : 'video';
//     final items = await ApiService.fetchFavoriteData(contentType: apiType);
//
//     if (!mounted) return;
//
//     FavoriteManager.instance.replaceFavoritesFromApi(apiType, items);
//     setState(() => isLoading = false);
//   }
//
//   // 2. Fetch Recently Read from API (content-api/recent-track-data)
//   Future<void> _loadRecentDataForCurrentType({bool forceRefresh = false}) async {
//     if (!kIsWeb) return;
//
//     final isBook = contentType == 'Books';
//     if (!forceRefresh) {
//       if (isBook && hasLoadedRecentBooks) return;
//       if (!isBook && hasLoadedRecentVideos) return;
//     }
//
//     setState(() => isLoading = true);
//
//     final apiType = isBook ? 'book' : 'video';
//     final items = await ApiService.fetchRecentTrackData(contentType: apiType);
//
//     if (!mounted) return;
//
//     setState(() {
//       if (isBook) {
//         recentBooks = items;
//         hasLoadedRecentBooks = true;
//       } else {
//         recentVideos = items;
//         hasLoadedRecentVideos = true;
//       }
//       isLoading = false;
//     });
//   }
//
//   Future<void> _openBookById(int bookId) async {
//     setState(() => isFetchingBookDetail = true);
//
//     final detail = await ApiService.fetchBookDetails(bookId);
//     if (!mounted) return;
//
//     setState(() {
//       isFetchingBookDetail = false;
//       activeRecentBookDetail = detail;
//     });
//
//     if (detail != null && kIsWeb && bookId > 0) {
//       ApiService.trackUserActivity(contentId: bookId, contentType: 'book');
//     }
//   }
//
//   void _playFavoriteVideo(FavoriteItemModel selectedItem, int index) {
//     final allFavVideos = FavoriteManager.instance.favoriteVideos;
//     final playlist = allFavVideos.map((v) {
//       return VideoDataModel(
//         id: v.id,
//         title: v.title,
//         part: '',
//         videoType: 'bucket',
//         videoUrl: v.mediaUrl,
//         isWatched: false,
//         isFavorite: true,
//       );
//     }).toList();
//
//     setState(() {
//       activeVideoPlaylist = playlist;
//       activeVideoStartIndex = index;
//       activePlayerTitle = selectedItem.title;
//       activePlayerSeries = 'MY FAVORITES';
//       activePlayerCover = selectedItem.displayImage;
//       activePlayerBookId = selectedItem.parentBookId ?? 0;
//       isWatchingVideo = true;
//     });
//   }
//
//   void _playRecentVideo(RecentTrackItemModel selectedItem, int index) {
//     final playlist = recentVideos.map((v) {
//       final isFav = FavoriteManager.instance.isFavorite(FavoriteContentType.video, v.id) || v.isFavorite;
//       return VideoDataModel(
//         id: v.id,
//         title: v.name,
//         part: '',
//         videoType: 'bucket',
//         videoUrl: v.url,
//         isWatched: true,
//         isFavorite: isFav,
//       );
//     }).toList();
//
//     setState(() {
//       activeVideoPlaylist = playlist;
//       activeVideoStartIndex = index;
//       activePlayerTitle = selectedItem.name;
//       activePlayerSeries = 'RECENTLY WATCHED';
//       activePlayerCover = selectedItem.displayImage;
//       activePlayerBookId = selectedItem.id;
//       isWatchingVideo = true;
//     });
//   }
//
//   void _handleSignOut() {
//     setState(() => isMenuOpen = false);
//     ApiService.clearSession();
//
//     if (kIsWeb) {
//       web.window.location.href = '/';
//     }
//   }
//
//   @override
//   Component build(BuildContext context) {
//     if (isWatchingVideo && activeVideoPlaylist.isNotEmpty) {
//       return BookVideoPlayer(
//         bookId: activePlayerBookId,
//         bookTitle: activePlayerTitle,
//         seriesName: activePlayerSeries,
//         bookCoverUrl: activePlayerCover,
//         videos: activeVideoPlaylist,
//         initialIndex: activeVideoStartIndex,
//         onBack: () {
//           setState(() => isWatchingVideo = false);
//           if (activeTab == 'RecentlyRead') {
//             _loadRecentDataForCurrentType(forceRefresh: true);
//           }
//         },
//       );
//     }
//
//     return div(classes: 'app-container', [
//       // TOP NAVBAR
//       header(classes: 'top-navbar', [
//         div(classes: 'logo-section', [
//           div(classes: 'logo-wrapper', [
//             img(src: '/logos/web-studyville-logo.png', alt: 'Logo', classes: 'logo-img'),
//             div(classes: 'shimmer-effect', []),
//           ]),
//           span(classes: 'brand-text', [
//             RSText('DigiGyan', style: NunitoStyle.f28_R.styleWith(color: RSColor.white)),
//           ])
//         ]),
//
//         div(classes: 'profile-wrapper', [
//           div(
//             classes: 'user-profile',
//             events: {'click': (e) => setState(() => isMenuOpen = !isMenuOpen)},
//             [
//               div(classes: 'avatar-circle', [
//                 RSText('U', style: NunitoStyle.f14_B.styleWith(color: RSColor.cbtBlack)),
//               ]),
//               RSText('Guest', style: NunitoStyle.f12_B.styleWith(color: RSColor.white)),
//               span(classes: 'material-symbols-outlined dropdown-icon', [
//                 text(isMenuOpen ? 'keyboard_arrow_up' : 'keyboard_arrow_down')
//               ]),
//             ],
//           ),
//
//           // if (isMenuOpen)
//           //   div(classes: 'dropdown-menu', [
//           //     RSText('SECRET MENU', style: NunitoStyle.f10_B.styleWith(color: RSColor.cbtGrey)),
//           //     div(classes: 'spacer-10', []),
//           //     _buildDropdownItem('description', 'Terms', RSColor.fontColor),
//           //     _buildDropdownItem('privacy_tip', 'Privacy', RSColor.fontColor),
//           //     _buildDropdownItem('help', 'Help', RSColor.fontColor),
//           //     div(classes: 'dropdown-divider', []),
//           //     _buildDropdownItem('logout', 'Sign Out', RSColor.error),
//           //   ]),
//
//           if (isMenuOpen)
//             div(classes: 'dropdown-menu', [
//               RSText('SECRET MENU', style: NunitoStyle.f10_B.styleWith(color: RSColor.cbtGrey)),
//               div(classes: 'spacer-10', []),
//               _buildDropdownItem('description', 'Terms', RSColor.fontColor),
//               _buildDropdownItem('privacy_tip', 'Privacy', RSColor.fontColor),
//               _buildDropdownItem('help', 'Help', RSColor.fontColor),
//               div(classes: 'dropdown-divider', []),
//               _buildDropdownItem(
//                 'logout',
//                 'Sign Out',
//                 RSColor.error,
//                 onClick: _handleSignOut,
//               ),
//             ]),
//
//         ]
//         ),
//       ]),
//
//       // MAIN CONTENT
//       div(classes: 'main-content', [
//         div(classes: 'hero-section card-3d', [
//           div(classes: 'greeting-text-thick', [text('Hi! Welcome to')]),
//           h1(classes: 'hero-title', [
//             span(classes: 'multicolor-text', [text('DigiGyan World! ')]),
//             span(classes: 'rainbow-anim', [text('🌈')]),
//           ]),
//           div(classes: 'magic-text-box', [text("Let's find your magic book! ✨")]),
//         ]),
//
//         div(classes: 'toolbar-section', [
//           div(classes: 'magic-toolbar-title', [text('MAGIC TOOLBAR ⚙️')]),
//           div(classes: 'spacer-20', []),
//           div(classes: 'toolbar-grid', [
//             _buildToolbarCard('Magic Scan', 'bg-blue', 'document_scanner', AppRoutes.qrScanner),
//             _buildToolbarCard('Manual Select', 'bg-green', 'description', AppRoutes.manualSelect),
//             _buildToolbarCard('All Content', 'bg-pink', 'receipt_long', AppRoutes.allContent),
//           ]),
//         ]),
//
//         // TABS: MY FAVORITES vs RECENTLY READ
//         div(classes: 'tabs-container', [
//           button(
//             classes: 'tab-btn btn-3d ${activeTab == 'Favorites' ? 'active-tab' : 'inactive-tab'}',
//             events: {'click': (e) => _switchTopTab('Favorites')},
//             [
//               span(classes: 'tab-icon', [text('❤️ ')]),
//               text('My Favorites')
//             ],
//           ),
//           button(
//             classes: 'tab-btn btn-3d ${activeTab == 'RecentlyRead' ? 'active-tab' : 'inactive-tab'}',
//             events: {'click': (e) => _switchTopTab('RecentlyRead')},
//             [
//               span(classes: 'tab-icon material-symbols-outlined', [text('schedule')]),
//               text(' Recently Read')
//             ],
//           ),
//         ]),
//
//         div(classes: 'section-divider-wrapper', [
//           span(classes: 'divider-text', [
//             text(activeTab == 'Favorites' ? 'YOUR FAVORITE COLLECTION 🌟' : 'JUMP BACK IN 🚀')
//           ]),
//         ]),
//
//         if (isLoading || isFetchingBookDetail)
//           div(classes: 'loader-container', [
//             div(classes: 'spinner', []),
//             RSText(
//               isFetchingBookDetail ? 'Opening Book...' : 'Summoning $contentType...',
//               style: NunitoStyle.f20_B.styleWith(color: RSColor.cbtblue),
//             )
//           ])
//         else if (activeTab == 'Favorites')
//           _buildFavoritesGrid()
//         else
//           _buildRecentlyReadGrid(),
//       ]),
//
//       if (activeRecentBookDetail != null) _buildBookQuickModal(activeRecentBookDetail!),
//
//       div(classes: 'floating-toggle card-3d', [
//         button(
//           classes: 'toggle-btn ${contentType == 'Books' ? 'active-book' : ''}',
//           events: {'click': (e) => _switchContent('Books')},
//           [text('📚 Books')],
//         ),
//         button(
//           classes: 'toggle-btn ${contentType == 'Animations' ? 'active-animation' : ''}',
//           events: {'click': (e) => _switchContent('Animations')},
//           [text('🎬 Animations')],
//         ),
//       ]),
//     ]);
//   }
//
//   // ===========================================================================
//   // FAVORITES GRID (REAL API DATA)
//   // ===========================================================================
//
//   Component _buildFavoritesGrid() {
//     if (contentType == 'Books') {
//       final favBooks = FavoriteManager.instance.favoriteBooks;
//       if (favBooks.isEmpty) {
//         return div(classes: 'loader-container', [
//           RSText('No favorite books yet ❤️', style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtGrey)),
//         ]);
//       }
//       return div(
//         classes: 'content-grid',
//         favBooks.map((book) => _buildFavoriteBookCard(book)).toList(),
//       );
//     } else {
//       final favVideos = FavoriteManager.instance.favoriteVideos;
//       if (favVideos.isEmpty) {
//         return div(classes: 'loader-container', [
//           RSText('No favorite animations yet ❤️', style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtGrey)),
//         ]);
//       }
//       return div(
//         classes: 'content-grid',
//         favVideos.asMap().entries.map((entry) => _buildFavoriteVideoCard(entry.value, entry.key)).toList(),
//       );
//     }
//   }
//
//   Component _buildFavoriteBookCard(FavoriteItemModel book) {
//     final coverImg = book.displayImage;
//
//     return div(classes: 'content-card', [
//       div(classes: 'book-cover-wrapper', [
//         div(
//           classes: 'book-placeholder',
//           attributes: coverImg.isNotEmpty
//               ? {
//             'style':
//             'background-image: url("$coverImg"); background-size: cover; background-position: center;',
//           }
//               : null,
//           [],
//         ),
//         div(
//           classes: 'fav-badge',
//           events: {
//             'click': (e) {
//               e.stopPropagation();
//               FavoriteManager.instance.toggleFavorite(book);
//             },
//           },
//           [text('❤️')],
//         ),
//       ]),
//       div(classes: 'card-text-wrapper', [
//         RSText(book.title, style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtBlack)),
//       ]),
//       div(classes: 'action-btn-row', [
//         button(
//           classes: 'action-btn btn-view',
//           events: {'click': (e) => _openBookById(book.id)},
//           [text('Open 🚀')],
//         ),
//       ]),
//     ]);
//   }
//
//   Component _buildFavoriteVideoCard(FavoriteItemModel videoItem, int index) {
//     final thumbImg = videoItem.displayImage;
//
//     return div(classes: 'content-card', [
//       div(
//         classes: 'video-thumbnail',
//         attributes: thumbImg.isNotEmpty
//             ? {
//           'style':
//           'background-image: url("$thumbImg"); background-size: cover; background-position: center;',
//         }
//             : null,
//         [
//           span(classes: 'hd-badge', [text('HD Video')]),
//           div(
//             classes: 'fav-badge',
//             events: {
//               'click': (e) {
//                 e.stopPropagation();
//                 FavoriteManager.instance.toggleFavorite(videoItem);
//               },
//             },
//             [text('❤️')],
//           ),
//           div(
//             classes: 'play-btn-box',
//             events: {'click': (e) => _playFavoriteVideo(videoItem, index)},
//             [
//               span(classes: 'material-symbols-outlined play-icon', [text('play_arrow')]),
//             ],
//           ),
//         ],
//       ),
//       div(classes: 'card-text-wrapper', [
//         RSText(videoItem.title, style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtBlack)),
//       ]),
//       button(
//         classes: 'action-btn btn-watch',
//         events: {'click': (e) => _playFavoriteVideo(videoItem, index)},
//         [text('Watch Now 🍿')],
//       ),
//     ]);
//   }
//
//   // ===========================================================================
//   // RECENTLY READ GRID
//   // ===========================================================================
//
//   Component _buildRecentlyReadGrid() {
//     if (contentType == 'Books') {
//       if (recentBooks.isEmpty) {
//         return div(classes: 'loader-container', [
//           RSText('No recently read books found yet 📚', style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtGrey)),
//         ]);
//       }
//       return div(
//         classes: 'content-grid',
//         recentBooks.map((book) => _buildRecentBookCard(book)).toList(),
//       );
//     } else {
//       if (recentVideos.isEmpty) {
//         return div(classes: 'loader-container', [
//           RSText('No recently watched animations found yet 🎬', style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtGrey)),
//         ]);
//       }
//       return div(
//         classes: 'content-grid',
//         recentVideos.asMap().entries.map((entry) => _buildRecentVideoCard(entry.value, entry.key)).toList(),
//       );
//     }
//   }
//
//   Component _buildRecentBookCard(RecentTrackItemModel book) {
//     final isFav = FavoriteManager.instance.isFavorite(FavoriteContentType.book, book.id) || book.isFavorite;
//     final coverImg = book.displayImage;
//
//     return div(classes: 'content-card', [
//       div(classes: 'book-cover-wrapper', [
//         div(
//           classes: 'book-placeholder',
//           attributes: coverImg.isNotEmpty
//               ? {
//             'style':
//             'background-image: url("$coverImg"); background-size: cover; background-position: center;',
//           }
//               : null,
//           [],
//         ),
//         div(
//           classes: 'fav-badge',
//           events: {
//             'click': (e) {
//               e.stopPropagation();
//               FavoriteManager.instance.toggleFavorite(FavoriteItemModel(
//                 id: book.id,
//                 contentType: FavoriteContentType.book,
//                 title: book.name,
//                 thumbnailUrl: coverImg,
//                 mediaUrl: book.url,
//                 parentBookId: book.id,
//               ));
//             },
//           },
//           [text(isFav ? '❤️' : '🤍')],
//         ),
//       ]),
//       div(classes: 'card-text-wrapper', [
//         RSText(book.name, style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtBlack)),
//       ]),
//       div(classes: 'action-btn-row', [
//         button(
//           classes: 'action-btn btn-view',
//           events: {'click': (e) => _openBookById(book.id)},
//           [text('Open 🚀')],
//         ),
//       ]),
//     ]);
//   }
//
//   Component _buildRecentVideoCard(RecentTrackItemModel videoItem, int index) {
//     final isFav = FavoriteManager.instance.isFavorite(FavoriteContentType.video, videoItem.id) || videoItem.isFavorite;
//     final thumbImg = videoItem.displayImage;
//
//     return div(classes: 'content-card', [
//       div(
//         classes: 'video-thumbnail',
//         attributes: thumbImg.isNotEmpty
//             ? {
//           'style':
//           'background-image: url("$thumbImg"); background-size: cover; background-position: center;',
//         }
//             : null,
//         [
//           span(classes: 'hd-badge', [text('HD Video')]),
//           div(
//             classes: 'fav-badge',
//             events: {
//               'click': (e) {
//                 e.stopPropagation();
//                 FavoriteManager.instance.toggleFavorite(FavoriteItemModel(
//                   id: videoItem.id,
//                   contentType: FavoriteContentType.video,
//                   title: videoItem.name,
//                   thumbnailUrl: thumbImg,
//                   mediaUrl: videoItem.url,
//                 ));
//               },
//             },
//             [text(isFav ? '❤️' : '🤍')],
//           ),
//           div(
//             classes: 'play-btn-box',
//             events: {'click': (e) => _playRecentVideo(videoItem, index)},
//             [
//               span(classes: 'material-symbols-outlined play-icon', [text('play_arrow')]),
//             ],
//           ),
//         ],
//       ),
//       div(classes: 'card-text-wrapper', [
//         RSText(videoItem.name, style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtBlack)),
//       ]),
//       button(
//         classes: 'action-btn btn-watch',
//         events: {'click': (e) => _playRecentVideo(videoItem, index)},
//         [text('Watch Now 🍿')],
//       ),
//     ]);
//   }
//
//   Component _buildBookQuickModal(BookDetailModel book) {
//     final hasVideos = book.videoData.isNotEmpty;
//     final ebookUrl = book.ebookUrl.trim();
//     final activityUrl = book.activityUrl.trim();
//     final tgUrl = book.tgUrl.trim();
//
//     return div(
//       classes: 'media-modal-overlay',
//       events: {'click': (e) => setState(() => activeRecentBookDetail = null)},
//       [
//         div(
//           classes: 'media-modal-card',
//           attributes: {'style': 'max-width: 520px;'},
//           events: {'click': (e) => e.stopPropagation()},
//           [
//             div(classes: 'media-modal-header', [
//               RSText(book.name, style: NunitoStyle.f20_B.styleWith(color: RSColor.cbtBlack)),
//               button(
//                 classes: 'modal-close-btn',
//                 events: {'click': (e) => setState(() => activeRecentBookDetail = null)},
//                 [text('×')],
//               ),
//             ]),
//             div(classes: 'resource-buttons-grid', [
//               if (hasVideos)
//                 button(
//                   classes: 'resource-btn btn-video btn-interactive',
//                   events: {
//                     'click': (e) {
//                       setState(() {
//                         activeRecentBookDetail = null;
//                         activeVideoPlaylist = book.videoData;
//                         activeVideoStartIndex = 0;
//                         activePlayerTitle = book.name;
//                         activePlayerSeries = book.category.name;
//                         activePlayerCover = book.icon;
//                         activePlayerBookId = book.id;
//                         isWatchingVideo = true;
//                       });
//                     },
//                   },
//                   [
//                     span(classes: 'material-symbols-outlined btn-icon', [text('movie')]),
//                     text('Watch Video'),
//                   ],
//                 ),
//               if (ebookUrl.isNotEmpty)
//                 a(
//                   href: ebookUrl,
//                   classes: 'resource-btn btn-flipbook btn-interactive',
//                   attributes: {
//                     'target': '_blank',
//                     'rel': 'noopener noreferrer',
//                     'style': 'text-decoration: none;',
//                   },
//                   [
//                     span(classes: 'material-symbols-outlined btn-icon', [text('menu_book')]),
//                     text('Flipbook'),
//                   ],
//                 ),
//               if (activityUrl.isNotEmpty)
//                 a(
//                   href: activityUrl,
//                   classes: 'resource-btn btn-flipbook btn-interactive',
//                   attributes: {
//                     'target': '_blank',
//                     'rel': 'noopener noreferrer',
//                     'style': 'text-decoration: none;',
//                   },
//                   [
//                     span(classes: 'material-symbols-outlined btn-icon', [text('quiz')]),
//                     text('Self Evaluate'),
//                   ],
//                 ),
//               if (tgUrl.isNotEmpty)
//                 a(
//                   href: tgUrl,
//                   classes: 'resource-btn btn-video btn-interactive',
//                   attributes: {
//                     'target': '_blank',
//                     'rel': 'noopener noreferrer',
//                     'style': 'text-decoration: none;',
//                   },
//                   [
//                     span(classes: 'material-symbols-outlined btn-icon', [text('assignment')]),
//                     text('Task Generator'),
//                   ],
//                 ),
//             ]),
//           ],
//         ),
//       ],
//     );
//   }
//
//   // Component _buildDropdownItem(String icon, String label, Color textColor) {
//   //   return div(classes: 'dropdown-item', [
//   //     span(classes: 'material-symbols-outlined', [text(icon)]),
//   //     RSText(label, style: NunitoStyle.f16_S.styleWith(color: textColor))
//   //   ]);
//   // }
//
//   Component _buildDropdownItem(
//       String icon,
//       String label,
//       Color textColor, {
//         VoidCallback? onClick,
//       }) {
//     return div(
//       classes: 'dropdown-item',
//       attributes: {'style': 'cursor: pointer;'},
//       events: onClick != null ? {'click': (e) => onClick()} : null,
//       [
//         span(classes: 'material-symbols-outlined', [text(icon)]),
//         RSText(label, style: NunitoStyle.f16_S.styleWith(color: textColor)),
//       ],
//     );
//   }
//
//   Component _buildToolbarCard(String title, String bgClass, String iconName, String targetRoute) {
//     return a(
//       href: targetRoute,
//       classes: 'toolbar-link',
//       attributes: {'style': 'text-decoration: none;'},
//       [
//         div(classes: 'toolbar-card', [
//           div(classes: 'icon-box $bgClass', [
//             span(classes: 'material-symbols-outlined icon-size text-white bouncing-icon', [text(iconName)]),
//           ]),
//           div(classes: 'toolbar-text-thick', [
//             RSText(title, style: NunitoStyle.f20_B.styleWith(color: RSColor.cbtBlack)),
//           ]),
//         ]),
//       ],
//     );
//   }
// }

import 'package:jaspr/dom.dart' hide Color;
import 'package:jaspr/jaspr.dart';

import '../constants/rs_color.dart';
import '../models/favorite_model.dart';
import '../models/manual_models.dart';
import '../models/recent_track_model.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/favorite_manager.dart';
import '../widgets/book_video_player.dart';
import '../widgets/style/rs_style.dart';
import '../widgets/style/rs_t_i_b.dart';
import 'package:universal_web/web.dart' as web;

@client
class HomePage extends StatefulComponent {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String activeTab = 'Favorites';
  String contentType = 'Books';
  bool isMenuOpen = false;
  bool isLoading = false;

  // Recent Track API Data & Cache Flags
  List<RecentTrackItemModel> recentBooks = [];
  List<RecentTrackItemModel> recentVideos = [];
  bool hasLoadedRecentBooks = false;
  bool hasLoadedRecentVideos = false;

  // Quick Book Resource View & Video Player States
  BookDetailModel? activeRecentBookDetail;
  String activeBookFallbackCover = '';
  String? resourceNotice;
  bool isFetchingBookDetail = false;
  bool isWatchingVideo = false;
  List<VideoDataModel> activeVideoPlaylist = [];
  int activeVideoStartIndex = 0;
  String activePlayerTitle = '';
  String activePlayerSeries = '';
  String activePlayerCover = '';
  int activePlayerBookId = 0;

  @override
  void initState() {
    super.initState();
    FavoriteManager.instance.addListener(_onFavoriteUpdated);
    if (kIsWeb) {
      _loadFavoriteDataForCurrentType();
    }
  }

  @override
  void dispose() {
    FavoriteManager.instance.removeListener(_onFavoriteUpdated);
    super.dispose();
  }

  void _onFavoriteUpdated() {
    if (mounted) setState(() {});
  }

  // Top Tab Switch ('Favorites' vs 'RecentlyRead')
  Future<void> _switchTopTab(String tab) async {
    setState(() => activeTab = tab);
    if (!kIsWeb) return;

    if (tab == 'Favorites') {
      await _loadFavoriteDataForCurrentType();
    } else if (tab == 'RecentlyRead') {
      await _loadRecentDataForCurrentType();
    }
  }

  // Bottom Toggle Switch ('Books' vs 'Animations')
  Future<void> _switchContent(String type) async {
    if (contentType == type) return;
    setState(() => contentType = type);
    if (!kIsWeb) return;

    if (activeTab == 'Favorites') {
      await _loadFavoriteDataForCurrentType();
    } else {
      await _loadRecentDataForCurrentType();
    }
  }

  // 1. Fetch Favorites from API (content-api/favorite-data)
  Future<void> _loadFavoriteDataForCurrentType() async {
    if (!kIsWeb) return;
    setState(() => isLoading = true);

    final isBook = contentType == 'Books';
    final apiType = isBook ? 'book' : 'video';
    final items = await ApiService.fetchFavoriteData(contentType: apiType);

    if (!mounted) return;

    FavoriteManager.instance.replaceFavoritesFromApi(apiType, items);
    setState(() => isLoading = false);
  }

  // 2. Fetch Recently Read from API (content-api/recent-track-data)
  Future<void> _loadRecentDataForCurrentType({bool forceRefresh = false}) async {
    if (!kIsWeb) return;

    final isBook = contentType == 'Books';
    if (!forceRefresh) {
      if (isBook && hasLoadedRecentBooks) return;
      if (!isBook && hasLoadedRecentVideos) return;
    }

    setState(() => isLoading = true);

    final apiType = isBook ? 'book' : 'video';
    final items = await ApiService.fetchRecentTrackData(contentType: apiType);

    if (!mounted) return;

    setState(() {
      if (isBook) {
        recentBooks = items;
        hasLoadedRecentBooks = true;
      } else {
        recentVideos = items;
        hasLoadedRecentVideos = true;
      }
      isLoading = false;
    });
  }

  Future<void> _openBookById(int bookId, {String fallbackCover = ''}) async {
    setState(() {
      isFetchingBookDetail = true;
      resourceNotice = null;
    });

    final detail = await ApiService.fetchBookDetails(bookId);
    if (!mounted) return;

    setState(() {
      isFetchingBookDetail = false;
      activeBookFallbackCover = fallbackCover;
      activeRecentBookDetail = detail;
    });

    if (detail != null && kIsWeb && bookId > 0) {
      ApiService.trackUserActivity(contentId: bookId, contentType: 'book');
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

  void _playFavoriteVideo(FavoriteItemModel selectedItem, int index) {
    final allFavVideos = FavoriteManager.instance.favoriteVideos;
    final playlist = allFavVideos.map((v) {
      return VideoDataModel(
        id: v.id,
        title: v.title,
        part: '',
        videoType: 'bucket',
        videoUrl: v.mediaUrl,
        isWatched: false,
        isFavorite: true,
      );
    }).toList();

    setState(() {
      activeVideoPlaylist = playlist;
      activeVideoStartIndex = index;
      activePlayerTitle = selectedItem.title;
      activePlayerSeries = 'MY FAVORITES';
      activePlayerCover = selectedItem.displayImage;
      activePlayerBookId = selectedItem.parentBookId ?? 0;
      isWatchingVideo = true;
    });
  }

  void _playRecentVideo(RecentTrackItemModel selectedItem, int index) {
    final playlist = recentVideos.map((v) {
      final isFav = FavoriteManager.instance.isFavorite(FavoriteContentType.video, v.id) || v.isFavorite;
      return VideoDataModel(
        id: v.id,
        title: v.name,
        part: '',
        videoType: 'bucket',
        videoUrl: v.url,
        isWatched: true,
        isFavorite: isFav,
      );
    }).toList();

    setState(() {
      activeVideoPlaylist = playlist;
      activeVideoStartIndex = index;
      activePlayerTitle = selectedItem.name;
      activePlayerSeries = 'RECENTLY WATCHED';
      activePlayerCover = selectedItem.displayImage;
      activePlayerBookId = selectedItem.id;
      isWatchingVideo = true;
    });
  }

  // void _handleSignOut() {
  //   setState(() => isMenuOpen = false);
  //   ApiService.clearSession();
  //
  //   if (kIsWeb) {
  //     web.window.location.href = '/';
  //   }
  // }

  void _handleSignOut() {
    setState(() => isMenuOpen = false);
    ApiService.clearSession();

    if (kIsWeb) {
      web.window.location.replace('/');
    }
  }

  @override
  Component build(BuildContext context) {
    if (isWatchingVideo && activeVideoPlaylist.isNotEmpty) {
      return BookVideoPlayer(
        bookId: activePlayerBookId,
        bookTitle: activePlayerTitle,
        seriesName: activePlayerSeries,
        bookCoverUrl: activePlayerCover,
        videos: activeVideoPlaylist,
        initialIndex: activeVideoStartIndex,
        onBack: () {
          setState(() => isWatchingVideo = false);
          if (activeTab == 'RecentlyRead') {
            _loadRecentDataForCurrentType(forceRefresh: true);
          }
        },
      );
    }

    if (activeRecentBookDetail != null) {
      return _buildLearningResourcesView(activeRecentBookDetail!);
    }

    return div(classes: 'app-container', [
      if (ApiService.isLoggedIn)
        script(content: '''
          (function() {
            if (window._dgHomeBackLocked) return;
            window._dgHomeBackLocked = true;
            history.pushState(null, '', '/home');
            window.addEventListener('popstate', function() {
              if (window.location.pathname === '/home' && localStorage.getItem('digigyan_user_token')) {
                history.pushState(null, '', '/home');
              }
            });
          })();
        '''),
      // TOP NAVBAR
      header(classes: 'top-navbar', [
        div(classes: 'logo-section', [
          div(classes: 'logo-wrapper', [
            img(src: '/logos/web-studyville-logo.png', alt: 'Logo', classes: 'logo-img'),
            div(classes: 'shimmer-effect', []),
          ]),
          span(classes: 'brand-text', [
            RSText('StudyVille', style: NunitoStyle.f28_R.styleWith(color: RSColor.white)),
          ])
        ]),

        div(classes: 'profile-wrapper', [
          div(
            classes: 'user-profile',
            events: {'click': (e) => setState(() => isMenuOpen = !isMenuOpen)},
            [
              div(classes: 'avatar-circle', [
                RSText('U', style: NunitoStyle.f14_B.styleWith(color: RSColor.cbtBlack)),
              ]),
              RSText('Guest', style: NunitoStyle.f12_B.styleWith(color: RSColor.white)),
              span(classes: 'material-symbols-outlined dropdown-icon', [
                text(isMenuOpen ? 'keyboard_arrow_up' : 'keyboard_arrow_down')
              ]),
            ],
          ),

          // if (isMenuOpen)
          //   div(classes: 'dropdown-menu', [
          //     RSText('SECRET MENU', style: NunitoStyle.f10_B.styleWith(color: RSColor.cbtGrey)),
          //     div(classes: 'spacer-10', []),
          //     _buildDropdownItem('description', 'Terms', RSColor.fontColor),
          //     _buildDropdownItem('privacy_tip', 'Privacy', RSColor.fontColor),
          //     _buildDropdownItem('help', 'Help', RSColor.fontColor),
          //     div(classes: 'dropdown-divider', []),
          //     _buildDropdownItem('logout', 'Sign Out', RSColor.error),
          //   ]),

          if (isMenuOpen)
            div(classes: 'dropdown-menu', [
              RSText('SECRET MENU', style: NunitoStyle.f10_B.styleWith(color: RSColor.cbtGrey)),
              div(classes: 'spacer-10', []),
              _buildDropdownItem('description', 'Terms', RSColor.fontColor),
              _buildDropdownItem('privacy_tip', 'Privacy', RSColor.fontColor),
              _buildDropdownItem('help', 'Help', RSColor.fontColor),
              div(classes: 'dropdown-divider', []),
              _buildDropdownItem(
                'logout',
                'Sign Out',
                RSColor.error,
                onClick: _handleSignOut,
              ),
            ]),
        ]),
      ]),

      // MAIN CONTENT
      div(classes: 'main-content', [
        div(classes: 'hero-section card-3d', [
          div(classes: 'greeting-text-thick', [text('Hi! Welcome to')]),
          h1(classes: 'hero-title', [
            span(classes: 'multicolor-text', [text('StudyVille World! ')]),
            span(classes: 'rainbow-anim', [text('🌈')]),
          ]),
          div(classes: 'magic-text-box', [text("Let's find your magic book! ✨")]),
        ]),

        div(classes: 'toolbar-section', [
          div(classes: 'magic-toolbar-title', [text('MAGIC TOOLBAR ⚙️')]),
          div(classes: 'spacer-20', []),
          div(classes: 'toolbar-grid', [
            _buildToolbarCard('Magic Scan', 'bg-blue', 'document_scanner', AppRoutes.qrScanner),
            _buildToolbarCard('Manual Select', 'bg-green', 'description', AppRoutes.manualSelect),
            _buildToolbarCard('All Content', 'bg-pink', 'receipt_long', AppRoutes.allContent),
          ]),
        ]),

        // TABS: MY FAVORITES vs RECENTLY READ
        div(classes: 'tabs-container', [
          button(
            classes: 'tab-btn btn-3d ${activeTab == 'Favorites' ? 'active-tab' : 'inactive-tab'}',
            events: {'click': (e) => _switchTopTab('Favorites')},
            [
              span(classes: 'tab-icon', [text('❤️ ')]),
              text('My Favorites')
            ],
          ),
          button(
            classes: 'tab-btn btn-3d ${activeTab == 'RecentlyRead' ? 'active-tab' : 'inactive-tab'}',
            events: {'click': (e) => _switchTopTab('RecentlyRead')},
            [
              span(classes: 'tab-icon material-symbols-outlined', [text('schedule')]),
              text(' Recently Read')
            ],
          ),
        ]),

        div(classes: 'section-divider-wrapper', [
          span(classes: 'divider-text', [
            text(activeTab == 'Favorites' ? 'YOUR FAVORITE COLLECTION 🌟' : 'JUMP BACK IN 🚀')
          ]),
        ]),

        if (isLoading || isFetchingBookDetail)
          div(classes: 'loader-container', [
            div(classes: 'spinner', []),
            RSText(
              isFetchingBookDetail ? 'Opening Book...' : 'Summoning $contentType...',
              style: NunitoStyle.f20_B.styleWith(color: RSColor.primary),
            )
          ])
        else if (activeTab == 'Favorites')
          _buildFavoritesGrid()
        else
          _buildRecentlyReadGrid(),
      ]),

      div(classes: 'floating-toggle card-3d', [
        button(
          classes: 'toggle-btn ${contentType == 'Books' ? 'active-book' : ''}',
          events: {'click': (e) => _switchContent('Books')},
          [text('📚 Books')],
        ),
        button(
          classes: 'toggle-btn ${contentType == 'Animations' ? 'active-animation' : ''}',
          events: {'click': (e) => _switchContent('Animations')},
          [text('🎬 Animations')],
        ),
      ]),
    ]);
  }

  // ===========================================================================
  // FAVORITES GRID (REAL API DATA)
  // ===========================================================================

  Component _buildFavoritesGrid() {
    if (contentType == 'Books') {
      final favBooks = FavoriteManager.instance.favoriteBooks;
      if (favBooks.isEmpty) {
        return div(classes: 'loader-container', [
          RSText('No favorite books yet ❤️', style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtGrey)),
        ]);
      }
      return div(
        classes: 'content-grid',
        favBooks.map((book) => _buildFavoriteBookCard(book)).toList(),
      );
    } else {
      final favVideos = FavoriteManager.instance.favoriteVideos;
      if (favVideos.isEmpty) {
        return div(classes: 'loader-container', [
          RSText('No favorite animations yet ❤️', style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtGrey)),
        ]);
      }
      return div(
        classes: 'content-grid',
        favVideos.asMap().entries.map((entry) => _buildFavoriteVideoCard(entry.value, entry.key)).toList(),
      );
    }
  }

  Component _buildFavoriteBookCard(FavoriteItemModel book) {
    final coverImg = book.displayImage;

    return div(classes: 'content-card', [
      div(classes: 'book-cover-wrapper', [
        div(
          classes: 'book-placeholder',
          attributes: coverImg.isNotEmpty
              ? {
            'style':
            'background-image: url("$coverImg"); background-size: cover; background-position: center;',
          }
              : null,
          [],
        ),
        div(
          classes: 'fav-badge',
          events: {
            'click': (e) {
              e.stopPropagation();
              FavoriteManager.instance.toggleFavorite(book);
            },
          },
          [text('❤️')],
        ),
      ]),
      div(classes: 'card-text-wrapper', [
        RSText(book.title, style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtBlack)),
      ]),
      div(classes: 'action-btn-row', [
        button(
          classes: 'action-btn btn-view',
          events: {'click': (e) => _openBookById(book.id, fallbackCover: coverImg)},
          [text('Open 🚀')],
        ),
      ]),
    ]);
  }

  Component _buildFavoriteVideoCard(FavoriteItemModel videoItem, int index) {
    final thumbImg = videoItem.displayImage;

    return div(classes: 'content-card', [
      div(
        classes: 'video-thumbnail',
        attributes: thumbImg.isNotEmpty
            ? {
          'style':
          'background-image: url("$thumbImg"); background-size: cover; background-position: center;',
        }
            : null,
        [
          span(classes: 'hd-badge', [text('HD Video')]),
          div(
            classes: 'fav-badge',
            events: {
              'click': (e) {
                e.stopPropagation();
                FavoriteManager.instance.toggleFavorite(videoItem);
              },
            },
            [text('❤️')],
          ),
          div(
            classes: 'play-btn-box',
            events: {'click': (e) => _playFavoriteVideo(videoItem, index)},
            [
              span(classes: 'material-symbols-outlined play-icon', [text('play_arrow')]),
            ],
          ),
        ],
      ),
      div(classes: 'card-text-wrapper', [
        RSText(videoItem.title, style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtBlack)),
      ]),
      button(
        classes: 'action-btn btn-watch',
        events: {'click': (e) => _playFavoriteVideo(videoItem, index)},
        [text('Watch Now 🍿')],
      ),
    ]);
  }

  // ===========================================================================
  // RECENTLY READ GRID
  // ===========================================================================

  Component _buildRecentlyReadGrid() {
    if (contentType == 'Books') {
      if (recentBooks.isEmpty) {
        return div(classes: 'loader-container', [
          RSText('No recently read books found yet 📚', style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtGrey)),
        ]);
      }
      return div(
        classes: 'content-grid',
        recentBooks.map((book) => _buildRecentBookCard(book)).toList(),
      );
    } else {
      if (recentVideos.isEmpty) {
        return div(classes: 'loader-container', [
          RSText('No recently watched animations found yet 🎬', style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtGrey)),
        ]);
      }
      return div(
        classes: 'content-grid',
        recentVideos.asMap().entries.map((entry) => _buildRecentVideoCard(entry.value, entry.key)).toList(),
      );
    }
  }

  Component _buildRecentBookCard(RecentTrackItemModel book) {
    final isFav = FavoriteManager.instance.isFavorite(FavoriteContentType.book, book.id) || book.isFavorite;
    final coverImg = book.displayImage;

    return div(classes: 'content-card', [
      div(classes: 'book-cover-wrapper', [
        div(
          classes: 'book-placeholder',
          attributes: coverImg.isNotEmpty
              ? {
            'style':
            'background-image: url("$coverImg"); background-size: cover; background-position: center;',
          }
              : null,
          [],
        ),
        div(
          classes: 'fav-badge',
          events: {
            'click': (e) {
              e.stopPropagation();
              FavoriteManager.instance.toggleFavorite(FavoriteItemModel(
                id: book.id,
                contentType: FavoriteContentType.book,
                title: book.name,
                thumbnailUrl: coverImg,
                mediaUrl: book.url,
                parentBookId: book.id,
              ));
            },
          },
          [text(isFav ? '❤️' : '🤍')],
        ),
      ]),
      div(classes: 'card-text-wrapper', [
        RSText(book.name, style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtBlack)),
      ]),
      div(classes: 'action-btn-row', [
        button(
          classes: 'action-btn btn-view',
          events: {'click': (e) => _openBookById(book.id, fallbackCover: coverImg)},
          [text('Open 🚀')],
        ),
      ]),
    ]);
  }

  Component _buildRecentVideoCard(RecentTrackItemModel videoItem, int index) {
    final isFav = FavoriteManager.instance.isFavorite(FavoriteContentType.video, videoItem.id) || videoItem.isFavorite;
    final thumbImg = videoItem.displayImage;

    return div(classes: 'content-card', [
      div(
        classes: 'video-thumbnail',
        attributes: thumbImg.isNotEmpty
            ? {
          'style':
          'background-image: url("$thumbImg"); background-size: cover; background-position: center;',
        }
            : null,
        [
          span(classes: 'hd-badge', [text('HD Video')]),
          div(
            classes: 'fav-badge',
            events: {
              'click': (e) {
                e.stopPropagation();
                FavoriteManager.instance.toggleFavorite(FavoriteItemModel(
                  id: videoItem.id,
                  contentType: FavoriteContentType.video,
                  title: videoItem.name,
                  thumbnailUrl: thumbImg,
                  mediaUrl: videoItem.url,
                ));
              },
            },
            [text(isFav ? '❤️' : '🤍')],
          ),
          div(
            classes: 'play-btn-box',
            events: {'click': (e) => _playRecentVideo(videoItem, index)},
            [
              span(classes: 'material-symbols-outlined play-icon', [text('play_arrow')]),
            ],
          ),
        ],
      ),
      div(classes: 'card-text-wrapper', [
        RSText(videoItem.name, style: NunitoStyle.f18_B.styleWith(color: RSColor.cbtBlack)),
      ]),
      button(
        classes: 'action-btn btn-watch',
        events: {'click': (e) => _playRecentVideo(videoItem, index)},
        [text('Watch Now 🍿')],
      ),
    ]);
  }

  // ===========================================================================
  // FULL LEARNING RESOURCES VIEW (MANUAL SELECT STYLE)
  // ===========================================================================

  Component _buildLearningResourcesView(BookDetailModel book) {
    final coverUrl = book.icon.trim().isNotEmpty
        ? book.icon.trim()
        : activeBookFallbackCover;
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
            'style':
            'width: 100%; max-width: 62rem; display: flex; flex-direction: column; gap: 1.5rem;',
          },
          [
            // Top-Left Back Button
            div(
              attributes: {
                'style':
                'display: flex; align-items: center; justify-content: flex-start;',
              },
              [
                button(
                  type: ButtonType.button,
                  events: {
                    'click': (e) => setState(() {
                      activeRecentBookDetail = null;
                      resourceNotice = null;
                    }),
                  },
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
                    text('Back to Home'),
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

                    div(
                      attributes: {
                        'style':
                        'display: grid; grid-template-columns: repeat(auto-fit, minmax(12rem, 1fr)); gap: 1.15rem;',
                      },
                      [
                        _buildResourceTile(
                          title: 'Watch Video',
                          iconName: 'movie',
                          accentColor: '#F05252',
                          bgTint: '#FEF2F2',
                          onTap: () {
                            if (hasVideos) {
                              setState(() {
                                activeVideoPlaylist = book.videoData;
                                activeVideoStartIndex = 0;
                                activePlayerTitle = book.name;
                                activePlayerSeries = book.category.name;
                                activePlayerCover = coverUrl;
                                activePlayerBookId = book.id;
                                isWatchingVideo = true;
                              });
                            } else {
                              _showNotice('No animation videos available for this book.');
                            }
                          },
                        ),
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

  // Component _buildDropdownItem(String icon, String label, Color textColor) {
  //   return div(classes: 'dropdown-item', [
  //     span(classes: 'material-symbols-outlined', [text(icon)]),
  //     RSText(label, style: NunitoStyle.f16_S.styleWith(color: textColor))
  //   ]);
  // }

  Component _buildDropdownItem(
      String icon,
      String label,
      Color textColor, {
        VoidCallback? onClick,
      }) {
    return div(
      classes: 'dropdown-item',
      attributes: {'style': 'cursor: pointer;'},
      events: onClick != null ? {'click': (e) => onClick()} : null,
      [
        span(classes: 'material-symbols-outlined', [text(icon)]),
        RSText(label, style: NunitoStyle.f16_S.styleWith(color: textColor)),
      ],
    );
  }

  Component _buildToolbarCard(String title, String bgClass, String iconName, String targetRoute) {
    return a(
      href: targetRoute,
      classes: 'toolbar-link',
      attributes: {'style': 'text-decoration: none;'},
      [
        div(classes: 'toolbar-card', [
          div(classes: 'icon-box $bgClass', [
            span(classes: 'material-symbols-outlined icon-size text-white bouncing-icon', [text(iconName)]),
          ]),
          div(classes: 'toolbar-text-thick', [
            RSText(title, style: NunitoStyle.f20_B.styleWith(color: RSColor.cbtBlack)),
          ]),
        ]),
      ],
    );
  }
}