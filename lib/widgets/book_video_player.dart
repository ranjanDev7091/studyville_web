import 'package:jaspr/dom.dart' hide Color;
import 'package:jaspr/jaspr.dart';

import '../models/favorite_model.dart';
import '../models/manual_models.dart';
import '../services/api_service.dart';
import '../services/favorite_manager.dart';

class BookVideoPlayer extends StatefulComponent {
  final int bookId;
  final String bookTitle;
  final String seriesName;
  final String bookCoverUrl;
  final List<VideoDataModel> videos;
  final int initialIndex;
  final VoidCallback onBack;

  const BookVideoPlayer({
    Key? key,
    this.bookId = 0,
    required this.bookTitle,
    required this.seriesName,
    required this.bookCoverUrl,
    required this.videos,
    this.initialIndex = 0,
    required this.onBack,
  }) : super(key: key);

  @override
  State<BookVideoPlayer> createState() => _BookVideoPlayerState();
}

class _BookVideoPlayerState extends State<BookVideoPlayer> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = component.initialIndex < component.videos.length ? component.initialIndex : 0;

    FavoriteManager.instance.syncVideosFromApi(
      component.videos,
      bookId: component.bookId,
      bookTitle: component.bookTitle,
      seriesName: component.seriesName,
      bookCoverUrl: component.bookCoverUrl,
    );

    FavoriteManager.instance.addListener(_onFavoriteChanged);

    // Pehla video open hote hi backend par track karo
    if (kIsWeb && component.videos.isNotEmpty) {
      _trackVideoWatch(component.videos[currentIndex]);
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

  // void _trackVideoWatch(VideoDataModel video) {
  //   if (video.id <= 0) return;
  //   ApiService.trackUserActivity(
  //     contentId: video.id,
  //     contentType: 'video',
  //   );
  // }

  void _trackVideoWatch(VideoDataModel video) {
    if (video.id <= 0) return;
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        ApiService.trackUserActivity(
          contentId: video.id,
          contentType: 'video',
        );
      }
    });
  }

  void _selectVideo(int index) {
    if (index == currentIndex) return;
    setState(() {
      currentIndex = index;
    });

    // Naya chapter select karte hi backend par track karo
    if (kIsWeb) {
      _trackVideoWatch(component.videos[index]);
    }
  }

  Future<void> _toggleVideoFavorite(VideoDataModel item, int index) async {
    final itemTitle = item.title.isNotEmpty
        ? (item.part.isNotEmpty ? '${item.title} (${item.part})' : item.title)
        : '${component.bookTitle} - Part ${index + 1}';

    final favItem = FavoriteItemModel(
      id: item.id,
      contentType: FavoriteContentType.video,
      title: itemTitle,
      subtitle: component.seriesName,
      thumbnailUrl: component.bookCoverUrl,
      mediaUrl: item.videoUrl,
      parentBookId: component.bookId,
    );

    await FavoriteManager.instance.toggleFavorite(favItem);
  }

  @override
  Component build(BuildContext context) {
    if (component.videos.isEmpty) {
      return div(classes: 'bvp-page-wrapper', [
        div(classes: 'bvp-topbar', [
          button(
            classes: 'bvp-back-btn',
            events: {'click': (e) => component.onBack()},
            [span(classes: 'material-symbols-outlined', [text('arrow_back')])],
          ),
          div(classes: 'bvp-header-info', [
            h2(classes: 'bvp-book-title', [text(component.bookTitle)]),
            if (component.seriesName.isNotEmpty)
              span(classes: 'bvp-series-subtitle', [text(component.seriesName.toUpperCase())]),
          ]),
        ]),
        div(classes: 'bvp-empty-box', [
          text('No animation videos available for this book.'),
        ]),
      ]);
    }

    final currentVideo = component.videos[currentIndex];
    final currentTitle = currentVideo.title.isNotEmpty
        ? (currentVideo.part.isNotEmpty ? '${currentVideo.title} (${currentVideo.part})' : currentVideo.title)
        : '${component.bookTitle} - Part ${currentIndex + 1}';

    return div(classes: 'bvp-page-wrapper', [
      header(classes: 'bvp-topbar', [
        button(
          classes: 'bvp-back-btn',
          events: {'click': (e) => component.onBack()},
          [
            span(classes: 'material-symbols-outlined bvp-back-icon', [text('arrow_back')]),
          ],
        ),
        div(classes: 'bvp-header-info', [
          h1(classes: 'bvp-book-title', [text(component.bookTitle)]),
          if (component.seriesName.isNotEmpty)
            span(classes: 'bvp-series-subtitle', [text(component.seriesName.toUpperCase())]),
        ]),
      ]),

      div(classes: 'bvp-main-grid', [
        div(classes: 'bvp-left-column', [
          div(classes: 'bvp-player-card', [
            div(classes: 'bvp-video-frame', [
              video(
                key: ValueKey('${currentVideo.id}_${currentVideo.videoUrl}'),
                src: currentVideo.videoUrl,
                attributes: {
                  'controls': 'true',
                  'autoplay': 'true',
                  'playsinline': 'true',
                  'controlsList': 'nodownload',
                  'class': 'bvp-html-video',
                },
                [],
              ),
            ]),
          ]),

          div(classes: 'bvp-control-bar', [
            div(classes: 'bvp-now-playing-pill', [
              text('NOW PLAYING '),
              span(classes: 'bvp-live-dot', []),
            ]),
            div(classes: 'bvp-current-title-box', [
              text(currentTitle),
            ]),
            a(
              href: currentVideo.videoUrl,
              classes: 'bvp-download-pill',
              attributes: {
                'target': '_blank',
                'download': '$currentTitle.mp4',
                'rel': 'noopener noreferrer',
              },
              [
                text('DOWNLOAD '),
                span(classes: 'material-symbols-outlined bvp-dl-icon', [text('download')]),
              ],
            ),
          ]),
        ]),

        aside(classes: 'bvp-right-column', [
          div(classes: 'bvp-playlist-header', [
            div(classes: 'bvp-playlist-heading-group', [
              h2(classes: 'bvp-playlist-title', [
                text('Animations '),
                span([text('🎬')]),
              ]),
              p(classes: 'bvp-playlist-sub', [text('Pick your next adventure!')]),
            ]),
            span(classes: 'bvp-parts-badge', [
              text('${component.videos.length} ${component.videos.length == 1 ? 'Part' : 'Parts'}'),
            ]),
          ]),

          div(classes: 'bvp-playlist-scroll', [
            ...component.videos.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isPlaying = index == currentIndex;
              final isFav = FavoriteManager.instance.isFavorite(FavoriteContentType.video, item.id);
              final itemTitle = item.title.isNotEmpty
                  ? (item.part.isNotEmpty ? '${item.title} (${item.part})' : item.title)
                  : 'Part ${index + 1}';

              return div(
                classes: 'bvp-playlist-item ${isPlaying ? 'bvp-item-active' : ''}',
                events: {'click': (e) => _selectVideo(index)},
                [
                  div(
                    classes: 'bvp-item-thumb',
                    attributes: {
                      'style': component.bookCoverUrl.isNotEmpty
                          ? 'background-image: url("${component.bookCoverUrl}");'
                          : '',
                    },
                    [
                      if (component.bookCoverUrl.isEmpty)
                        span(classes: 'material-symbols-outlined', [text('movie')]),
                    ],
                  ),
                  div(classes: 'bvp-item-details', [
                    div(classes: 'bvp-item-title', [text(itemTitle)]),
                    div(
                      classes: 'bvp-status-badge ${isPlaying ? 'bvp-badge-playing' : 'bvp-badge-play'}',
                      [
                        span(classes: 'material-symbols-outlined bvp-play-mini', [text('play_arrow')]),
                        text(isPlaying ? 'PLAYING' : 'PLAY'),
                      ],
                    ),
                  ]),
                  button(
                    type: ButtonType.button,
                    classes: 'bvp-star-btn ${isFav ? 'bvp-star-active' : ''}',
                    events: {
                      'click': (e) {
                        e.stopPropagation();
                        _toggleVideoFavorite(item, index);
                      },
                    },
                    [
                      span(classes: 'bvp-star-icon', [
                        text(isFav ? '❤️' : '🤍'),
                      ]),
                    ],
                  ),
                ],
              );
            }),
          ]),
        ]),
      ]),
    ]);
  }
}