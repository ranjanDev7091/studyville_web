class FavoriteContentType {
  static const String book = 'BOOK';
  static const String video = 'VIDEO';
}

class FavoriteResponseModel {
  final String status;
  final String message;
  final int pageCount;

  FavoriteResponseModel({
    required this.status,
    required this.message,
    this.pageCount = 0,
  });

  bool get isSuccess => status.toUpperCase() == 'SUCCESS';

  factory FavoriteResponseModel.fromJson(Map<String, dynamic> json) {
    return FavoriteResponseModel(
      status: json['STATUS']?.toString() ?? 'FAILED',
      message: json['MESSAGE']?.toString() ?? '',
      pageCount: json['PAGE_COUNT'] is int
          ? json['PAGE_COUNT']
          : int.tryParse('${json['PAGE_COUNT']}') ?? 0,
    );
  }
}

class FavoriteItemModel {
  final int id; // PR_ID / PR_CONTENT_ID
  final String contentType; // "BOOK" ya "VIDEO"
  final String title; // PR_NAME
  final String subtitle;
  final String thumbnailUrl;
  final String mediaUrl; // PR_URL
  final int? parentBookId;

  FavoriteItemModel({
    required this.id,
    required this.contentType,
    required this.title,
    this.subtitle = '',
    this.thumbnailUrl = '',
    this.mediaUrl = '',
    this.parentBookId,
  });

  String get uniqueKey => '${contentType.toUpperCase()}_$id';

  bool get isDirectVideoFile {
    final lower = mediaUrl.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.m3u8') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mov');
  }

  String get displayImage {
    if (thumbnailUrl.trim().isNotEmpty) return thumbnailUrl.trim();
    if (mediaUrl.trim().isNotEmpty && !isDirectVideoFile) return mediaUrl.trim();
    return '';
  }

  factory FavoriteItemModel.fromJson(Map<String, dynamic> json, String type) {
    final rawUrl = json['PR_URL']?.toString().trim() ?? '';
    final rawThumb = json['PR_THUMBNAIL_URL']?.toString().trim() ?? '';
    final normalizedType = type.toUpperCase() == 'VIDEO'
        ? FavoriteContentType.video
        : FavoriteContentType.book;

    return FavoriteItemModel(
      id: json['PR_ID'] is int
          ? json['PR_ID']
          : int.tryParse('${json['PR_ID']}') ?? 0,
      contentType: normalizedType,
      title: json['PR_NAME']?.toString().trim() ?? '',
      thumbnailUrl: rawThumb.isNotEmpty ? rawThumb : rawUrl,
      mediaUrl: rawUrl,
      parentBookId: normalizedType == FavoriteContentType.book
          ? (json['PR_ID'] is int ? json['PR_ID'] : int.tryParse('${json['PR_ID']}'))
          : null,
    );
  }
}