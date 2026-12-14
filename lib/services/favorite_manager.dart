


import 'package:jaspr/jaspr.dart';
import '../models/favorite_model.dart';
import '../models/manual_models.dart';
import 'api_service.dart';

class FavoriteManager {
  FavoriteManager._internal();
  static final FavoriteManager instance = FavoriteManager._internal();

  final Map<String, FavoriteItemModel> _favorites = {};
  final Set<String> _explicitlyUnfavoritedKeys = {};
  final Set<VoidCallback> _listeners = {};
  final Set<String> _inFlightRequests = {};

  void addListener(VoidCallback listener) => _listeners.add(listener);

  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  void _notifyListeners() {
    for (final listener in List<VoidCallback>.from(_listeners)) {
      listener();
    }
  }

  bool isFavorite(String contentType, int contentId) {
    return _favorites.containsKey('${contentType.toUpperCase()}_$contentId');
  }

  List<FavoriteItemModel> get favoriteBooks => _favorites.values
      .where((item) => item.contentType == FavoriteContentType.book)
      .toList();

  List<FavoriteItemModel> get favoriteVideos => _favorites.values
      .where((item) => item.contentType == FavoriteContentType.video)
      .toList();

  /// content-api/favorite-data se aayi fresh list ko sync karta hai
  void replaceFavoritesFromApi(String contentType, List<FavoriteItemModel> items) {
    final normalizedType = contentType.toUpperCase() == 'VIDEO'
        ? FavoriteContentType.video
        : FavoriteContentType.book;

    _favorites.removeWhere((_, item) => item.contentType == normalizedType);

    for (final item in items) {
      _explicitlyUnfavoritedKeys.remove(item.uniqueKey);
      _favorites[item.uniqueKey] = item;
    }
    _notifyListeners();
  }

  void syncBooksFromApi(List<BookModel> books, {String seriesName = ''}) {
    bool changed = false;
    for (final book in books) {
      final key = '${FavoriteContentType.book}_${book.id}';
      if (book.isFavorite && !_explicitlyUnfavoritedKeys.contains(key)) {
        if (!_favorites.containsKey(key)) {
          _favorites[key] = FavoriteItemModel(
            id: book.id,
            contentType: FavoriteContentType.book,
            title: book.name,
            subtitle: seriesName,
            thumbnailUrl: book.url,
            mediaUrl: book.url,
            parentBookId: book.id,
          );
          changed = true;
        }
      }
    }
    if (changed) _notifyListeners();
  }

  void syncVideosFromApi(
      List<VideoDataModel> videos, {
        required int bookId,
        required String bookTitle,
        required String seriesName,
        required String bookCoverUrl,
      }) {
    bool changed = false;
    for (final v in videos) {
      final key = '${FavoriteContentType.video}_${v.id}';
      if (v.isFavorite && !_explicitlyUnfavoritedKeys.contains(key)) {
        if (!_favorites.containsKey(key)) {
          final videoTitle = v.title.isNotEmpty
              ? (v.part.isNotEmpty ? '${v.title} (${v.part})' : v.title)
              : bookTitle;
          _favorites[key] = FavoriteItemModel(
            id: v.id,
            contentType: FavoriteContentType.video,
            title: videoTitle,
            subtitle: seriesName,
            thumbnailUrl: bookCoverUrl,
            mediaUrl: v.videoUrl,
            parentBookId: bookId,
          );
          changed = true;
        }
      }
    }
    if (changed) _notifyListeners();
  }

  Future<FavoriteResponseModel> toggleFavorite(FavoriteItemModel item) async {
    final key = item.uniqueKey;
    if (_inFlightRequests.contains(key)) {
      return FavoriteResponseModel(status: 'PENDING', message: 'Please wait...');
    }

    _inFlightRequests.add(key);
    final wasFavorite = _favorites.containsKey(key);

    if (wasFavorite) {
      _favorites.remove(key);
      _explicitlyUnfavoritedKeys.add(key);
    } else {
      _favorites[key] = item;
      _explicitlyUnfavoritedKeys.remove(key);
    }
    _notifyListeners();

    final response = await ApiService.toggleFavoriteContent(
      contentId: item.id,
      contentType: item.contentType,
    );

    _inFlightRequests.remove(key);

    if (!response.isSuccess) {
      if (wasFavorite) {
        _favorites[key] = item;
        _explicitlyUnfavoritedKeys.remove(key);
      } else {
        _favorites.remove(key);
        _explicitlyUnfavoritedKeys.add(key);
      }
      _notifyListeners();
    }

    return response;
  }
}