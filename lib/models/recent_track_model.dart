class RecentTrackItemModel {
  final int id;
  final String name;
  final String type;
  final String url;
  final String thumbnailUrl;
  final bool isFavorite;

  RecentTrackItemModel({
    required this.id,
    required this.name,
    required this.type,
    required this.url,
    required this.thumbnailUrl,
    required this.isFavorite,
  });

  String get displayImage {
    if (thumbnailUrl.trim().isNotEmpty) return thumbnailUrl.trim();
    if (url.trim().isNotEmpty && !isDirectVideoFile) return url.trim();
    return '';
  }

  bool get isDirectVideoFile {
    final lower = url.toLowerCase();
    return lower.endsWith('.mp4') ||
        lower.endsWith('.m3u8') ||
        lower.endsWith('.webm') ||
        lower.endsWith('.mov');
  }

  factory RecentTrackItemModel.fromJson(Map<String, dynamic> json) {
    return RecentTrackItemModel(
      id: json['PR_ID'] is int
          ? json['PR_ID']
          : int.tryParse('${json['PR_ID']}') ?? 0,
      name: json['PR_NAME']?.toString().trim() ?? '',
      type: json['PR_TYPE']?.toString().trim() ?? '',
      url: json['PR_URL']?.toString().trim() ?? '',
      thumbnailUrl: json['PR_THUMBNAIL_URL']?.toString().trim() ?? '',
      isFavorite: json['PR_IS_FAVORITE'] == true,
    );
  }
}

class TrackedActivityData {
  final int id;
  final int appType;
  final int bookId;
  final int chapterId;
  final int topicId;
  final String contentType;
  final int contentId;
  final bool status;
  final String createdAt;
  final String modifiedAt;
  final int accountId;

  TrackedActivityData({
    required this.id,
    required this.appType,
    required this.bookId,
    required this.chapterId,
    required this.topicId,
    required this.contentType,
    required this.contentId,
    required this.status,
    required this.createdAt,
    required this.modifiedAt,
    required this.accountId,
  });

  factory TrackedActivityData.fromJson(Map<String, dynamic> json) {
    return TrackedActivityData(
      id: json['PR_ID'] is int ? json['PR_ID'] : int.tryParse('${json['PR_ID']}') ?? 0,
      appType: json['PR_APP_TYPE'] is int ? json['PR_APP_TYPE'] : int.tryParse('${json['PR_APP_TYPE']}') ?? 0,
      bookId: json['PR_BOOK'] is int ? json['PR_BOOK'] : int.tryParse('${json['PR_BOOK']}') ?? 0,
      chapterId: json['PR_CHAPTER'] is int ? json['PR_CHAPTER'] : int.tryParse('${json['PR_CHAPTER']}') ?? 0,
      topicId: json['PR_TOPIC'] is int ? json['PR_TOPIC'] : int.tryParse('${json['PR_TOPIC']}') ?? 0,
      contentType: json['PR_CONTENT_TYPE']?.toString() ?? '',
      contentId: json['PR_CONTENT_ID'] is int ? json['PR_CONTENT_ID'] : int.tryParse('${json['PR_CONTENT_ID']}') ?? 0,
      status: json['PR_STATUS'] == true,
      createdAt: json['PR_CREATED_AT']?.toString() ?? '',
      modifiedAt: json['PR_MODIFIED_AT']?.toString() ?? '',
      accountId: json['PR_ACCOUNT'] is int ? json['PR_ACCOUNT'] : int.tryParse('${json['PR_ACCOUNT']}') ?? 0,
    );
  }
}

class TrackActivityResponseModel {
  final String status;
  final String message;
  final int pageCount;
  final TrackedActivityData? data;

  TrackActivityResponseModel({
    required this.status,
    required this.message,
    this.pageCount = 0,
    this.data,
  });

  bool get isSuccess => status.toUpperCase() == 'SUCCESS';

  factory TrackActivityResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['DATA'];
    return TrackActivityResponseModel(
      status: json['STATUS']?.toString() ?? 'FAILED',
      message: json['MESSAGE']?.toString() ?? '',
      pageCount: json['PAGE_COUNT'] is int
          ? json['PAGE_COUNT']
          : int.tryParse('${json['PAGE_COUNT']}') ?? 0,
      data: rawData is Map
          ? TrackedActivityData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
}