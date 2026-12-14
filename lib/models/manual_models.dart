class ClassModel {
  final int id;
  final String name;
  final String icon;

  ClassModel({
    required this.id,
    required this.name,
    required this.icon,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      id: json['PR_CLASS_ID'] is int
          ? json['PR_CLASS_ID']
          : int.tryParse('${json['PR_CLASS_ID']}') ?? 0,
      name: json['PR_NAME']?.toString() ?? '',
      icon: json['PR_ICON']?.toString() ?? '',
    );
  }
}

class BookModel {
  final int id;
  final String name;
  final String type;
  final String url;
  final bool isFavorite;

  BookModel({
    required this.id,
    required this.name,
    required this.type,
    required this.url,
    required this.isFavorite,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['PR_ID'] is int
          ? json['PR_ID']
          : int.tryParse('${json['PR_ID']}') ?? 0,
      name: json['PR_NAME']?.toString() ?? '',
      type: json['PR_TYPE']?.toString() ?? 'book',
      url: json['PR_URL']?.toString() ?? '',
      isFavorite: json['PR_IS_FAVORITE'] == true,
    );
  }
}

class VideoDataModel {
  final int id;
  final String title;
  final String part;
  final String videoType;
  final String videoUrl;
  final bool isWatched;
  final bool isFavorite;

  VideoDataModel({
    required this.id,
    required this.title,
    required this.part,
    required this.videoType,
    required this.videoUrl,
    required this.isWatched,
    required this.isFavorite,
  });

  factory VideoDataModel.fromJson(Map<String, dynamic> json) {
    return VideoDataModel(
      id: json['PR_ID'] is int
          ? json['PR_ID']
          : int.tryParse('${json['PR_ID']}') ?? 0,
      title: json['PR_TITLE']?.toString() ?? '',
      part: json['PR_PART']?.toString() ?? '',
      videoType: json['PR_VIDEO_TYPE']?.toString() ?? '',
      videoUrl: json['PR_VIDEO_URL']?.toString() ?? '',
      isWatched: json['PR_IS_WATCHED'] == true,
      isFavorite: json['PR_IS_FAVORITE'] == true,
    );
  }
}

class BookSubItem {
  final int id;
  final String name;
  final String icon;

  BookSubItem({required this.id, required this.name, required this.icon});

  factory BookSubItem.fromJson(Map<String, dynamic>? json) {
    if (json == null) return BookSubItem(id: 0, name: '', icon: '');
    return BookSubItem(
      id: json['PR_ID'] is int
          ? json['PR_ID']
          : int.tryParse('${json['PR_ID']}') ?? 0,
      name: json['PR_NAME']?.toString() ?? '',
      icon: json['PR_ICON']?.toString() ?? '',
    );
  }
}

// class BookDetailModel {
//   final int bookId;
//   final int id;
//   final int packageId;
//   final String name;
//   final String icon;
//   final bool isFavorite;
//   final BookSubItem category;
//   final BookSubItem bookClass;
//   final BookSubItem subject;
//   final List<VideoDataModel> videoData;
//   final String ebookUrl;
//   final String activityUrl;
//   final String tgUrl;
//
//   BookDetailModel({
//     required this.bookId,
//     required this.id,
//     required this.packageId,
//     required this.name,
//     required this.icon,
//     required this.isFavorite,
//     required this.category,
//     required this.bookClass,
//     required this.subject,
//     required this.videoData,
//     required this.ebookUrl,
//     required this.activityUrl,
//     required this.tgUrl,
//   });
//
//   factory BookDetailModel.fromJson(Map<String, dynamic> json) {
//     var rawVideos = json['PR_VIDEO_DATA'] as List? ?? [];
//     List<VideoDataModel> videos = rawVideos
//         .map((v) => VideoDataModel.fromJson(Map<String, dynamic>.from(v)))
//         .toList();
//
//     return BookDetailModel(
//       bookId: json['PR_BOOK_ID'] is int
//           ? json['PR_BOOK_ID']
//           : int.tryParse('${json['PR_BOOK_ID']}') ?? 0,
//       id: json['PR_ID'] is int
//           ? json['PR_ID']
//           : int.tryParse('${json['PR_ID']}') ?? 0,
//       packageId: json['PR_PACKAGE_ID'] is int
//           ? json['PR_PACKAGE_ID']
//           : int.tryParse('${json['PR_PACKAGE_ID']}') ?? 0,
//       name: json['PR_NAME']?.toString() ?? '',
//       icon: json['PR_ICON']?.toString() ?? '',
//       isFavorite: json['PR_IS_FAVORITE'] == true,
//       category: BookSubItem.fromJson(json['PR_CATEGORY']),
//       bookClass: BookSubItem.fromJson(json['PR_CLASS']),
//       subject: BookSubItem.fromJson(json['PR_SUBJECT']),
//       videoData: videos,
//       ebookUrl: json['PR_EBOOK_URL']?.toString() ?? '',
//       activityUrl: json['PR_ACTIVITY_URL']?.toString() ?? '',
//       tgUrl: json['PR_TG_URL']?.toString() ?? '',
//     );
//   }
// }

class BookDetailModel {
  final int bookId;
  final int id;
  final int packageId;
  final String name;
  final String icon;
  final bool isFavorite;
  final BookSubItem category;
  final BookSubItem bookClass;
  final BookSubItem subject;
  final List<VideoDataModel> videoData;
  final String ebookUrl;
  final String activityUrl;
  final String tgUrl;
  final String packageUrl;
  final String flipbookPackage;
  final String tgPackage;

  BookDetailModel({
    required this.bookId,
    required this.id,
    required this.packageId,
    required this.name,
    required this.icon,
    required this.isFavorite,
    required this.category,
    required this.bookClass,
    required this.subject,
    required this.videoData,
    required this.ebookUrl,
    required this.activityUrl,
    required this.tgUrl,
    this.packageUrl = '',
    this.flipbookPackage = '',
    this.tgPackage = '',
  });

  factory BookDetailModel.fromJson(Map<String, dynamic> json) {
    var rawVideos = json['PR_VIDEO_DATA'] as List? ?? [];
    List<VideoDataModel> videos = rawVideos
        .map((v) => VideoDataModel.fromJson(Map<String, dynamic>.from(v)))
        .toList();

    return BookDetailModel(
      bookId: json['PR_BOOK_ID'] is int
          ? json['PR_BOOK_ID']
          : int.tryParse('${json['PR_BOOK_ID']}') ?? 0,
      id: json['PR_ID'] is int
          ? json['PR_ID']
          : int.tryParse('${json['PR_ID']}') ?? 0,
      packageId: json['PR_PACKAGE_ID'] is int
          ? json['PR_PACKAGE_ID']
          : int.tryParse('${json['PR_PACKAGE_ID']}') ?? 0,
      name: json['PR_NAME']?.toString() ?? '',
      icon: json['PR_ICON']?.toString() ?? '',
      isFavorite: json['PR_IS_FAVORITE'] == true,
      category: BookSubItem.fromJson(json['PR_CATEGORY']),
      bookClass: BookSubItem.fromJson(json['PR_CLASS']),
      subject: BookSubItem.fromJson(json['PR_SUBJECT']),
      videoData: videos,
      ebookUrl: json['PR_EBOOK_URL']?.toString() ?? '',
      activityUrl: json['PR_ACTIVITY_URL']?.toString() ?? '',
      tgUrl: json['PR_TG_URL']?.toString() ?? '',
      packageUrl: json['PR_PACKAGE_URL']?.toString().trim() ?? '',
      flipbookPackage: json['PR_FLIPBOOK_PACKAGE']?.toString().trim() ?? '',
      tgPackage: json['PR_TG_PACKAGE']?.toString().trim() ?? '',
    );
  }
}