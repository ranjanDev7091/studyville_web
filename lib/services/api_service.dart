import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../constants/rs_u.dart';
import '../models/auth_response_model.dart';
import '../models/category_model.dart';
import '../models/favorite_model.dart';
import '../models/manual_models.dart';
import '../models/recent_track_model.dart';

class ApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 25),
      receiveTimeout: const Duration(seconds: 35),
      sendTimeout: const Duration(seconds: 25),
    ),
  );

  static const String _tokenStorageKey = 'digigyan_user_token';
  static const String _guestToken = '02e81bd0-5be0-4694-b117-7870471128ce';
  static String _cachedToken = '';

  // Global In-Memory Caches
  static List<CategoryModel>? _categoriesCache;
  static final Map<int, List<ClassModel>> _classesCache = {};
  static final Map<String, List<BookModel>> _booksCache = {};
  static final Map<int, BookDetailModel> _bookDetailsCache = {};
  static final Map<String, Future<dynamic>> _inFlightRequests = {};

  static void _clearApiCaches() {
    _categoriesCache = null;
    _classesCache.clear();
    _booksCache.clear();
    _bookDetailsCache.clear();
    _inFlightRequests.clear();
  }

  static bool get isLoggedIn {
    if (_cachedToken.isNotEmpty) return true;
    if (kIsWeb) {
      final saved = web.window.localStorage.getItem(_tokenStorageKey);
      return saved != null && saved.isNotEmpty;
    }
    return false;
  }

  static String get userToken {
    if (_cachedToken.isNotEmpty) return _cachedToken;
    if (kIsWeb) {
      final saved = web.window.localStorage.getItem(_tokenStorageKey);
      if (saved != null && saved.isNotEmpty) {
        _cachedToken = saved;
        return _cachedToken;
      }
    }
    return _guestToken;
  }

  static set userToken(String token) {
    _cachedToken = token.trim();
    _clearApiCaches();
    if (kIsWeb) {
      if (_cachedToken.isNotEmpty) {
        web.window.localStorage.setItem(_tokenStorageKey, _cachedToken);
      } else {
        web.window.localStorage.removeItem(_tokenStorageKey);
      }
    }
  }

  static void clearSession() {
    _cachedToken = '';
    _clearApiCaches();
    if (kIsWeb) {
      web.window.localStorage.removeItem(_tokenStorageKey);
    }
  }

  static Map<String, dynamic> get _cbtPayload => {
    "CBT_REQUEST_DATA": {
      "PR_APP_KEY": "studyville",
      "PR_TOKEN": userToken,
    }
  };

  /// Slow backend server par 3 automatic retries (kabhi jaldi fail nahi hoga)
  static Future<Response<dynamic>> _postWithRetry(
      String url, {
        required Map<String, dynamic> data,
        int maxRetries = 3,
      }) async {
    int attempt = 0;
    while (true) {
      try {
        return await _dio.post(url, data: data);
      } on DioException catch (e) {
        final isRetryable = e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout ||
            e.type == DioExceptionType.connectionError ||
            (e.response?.statusCode != null && e.response!.statusCode! >= 500);

        if (isRetryable && attempt < maxRetries) {
          attempt++;
          await Future.delayed(Duration(milliseconds: 500 * attempt));
          continue;
        }
        rethrow;
      }
    }
  }

  // 1. Fetch Categories (Series List)
  static Future<List<CategoryModel>> fetchCategories() async {
    if (!kIsWeb) return [];
    if (_categoriesCache != null && _categoriesCache!.isNotEmpty) {
      return _categoriesCache!;
    }

    const reqKey = 'categories';
    if (_inFlightRequests.containsKey(reqKey)) {
      return await _inFlightRequests[reqKey] as List<CategoryModel>;
    }

    final future = () async {
      try {
        final response = await _postWithRetry(RSUrls.categoryList, data: _cbtPayload);
        var responseData = response.data;
        if (responseData is String) responseData = jsonDecode(responseData);

        if (responseData != null && responseData['STATUS'] == 'SUCCESS') {
          final List data = responseData['DATA'] ?? [];
          final parsed = data.map((json) => CategoryModel.fromJson(json)).toList();
          if (parsed.isNotEmpty) {
            _categoriesCache = parsed;
          }
          return parsed;
        }
        return <CategoryModel>[];
      } catch (e) {
        print('API Error (Categories): $e');
        return <CategoryModel>[];
      } finally {
        _inFlightRequests.remove(reqKey);
      }
    }();

    _inFlightRequests[reqKey] = future;
    return future;
  }

  // 2. Fetch Classes (Grades List)
  static Future<List<ClassModel>> fetchClasses(int categoryId) async {
    if (!kIsWeb) return [];
    if (_classesCache.containsKey(categoryId) && _classesCache[categoryId]!.isNotEmpty) {
      return _classesCache[categoryId]!;
    }

    final reqKey = 'classes_$categoryId';
    if (_inFlightRequests.containsKey(reqKey)) {
      return await _inFlightRequests[reqKey] as List<ClassModel>;
    }

    final future = () async {
      try {
        final response = await _postWithRetry(
          RSUrls.classList,
          data: {
            "CBT_REQUEST_DATA": {
              "PR_APP_KEY": "studyville",
              "PR_TOKEN": userToken,
              "PR_CATEGORY_ID": categoryId.toString(),
            },
          },
        );
        var responseData = response.data;
        if (responseData is String) responseData = jsonDecode(responseData);

        if (responseData != null && responseData['STATUS'] == 'SUCCESS') {
          final List data = responseData['DATA'] ?? [];
          final parsed = data.map((json) => ClassModel.fromJson(json)).toList();
          if (parsed.isNotEmpty) {
            _classesCache[categoryId] = parsed;
          }
          return parsed;
        }
        return <ClassModel>[];
      } catch (e) {
        print('API Error (Classes): $e');
        return <ClassModel>[];
      } finally {
        _inFlightRequests.remove(reqKey);
      }
    }();

    _inFlightRequests[reqKey] = future;
    return future;
  }

  // 3. Fetch Books List
  static Future<List<BookModel>> fetchBooks(int categoryId, int classId) async {
    if (!kIsWeb) return [];
    final cacheKey = '${categoryId}_$classId';
    if (_booksCache.containsKey(cacheKey) && _booksCache[cacheKey]!.isNotEmpty) {
      return _booksCache[cacheKey]!;
    }

    final reqKey = 'books_$cacheKey';
    if (_inFlightRequests.containsKey(reqKey)) {
      return await _inFlightRequests[reqKey] as List<BookModel>;
    }

    final future = () async {
      try {
        final response = await _postWithRetry(
          RSUrls.book_list,
          data: {
            "CBT_REQUEST_DATA": {
              "PR_APP_KEY": "studyville",
              "PR_TOKEN": userToken,
              "PR_CATEGORY_ID": categoryId,
              "PR_CLASS_ID": classId,
            },
          },
        );
        var responseData = response.data;
        if (responseData is String) responseData = jsonDecode(responseData);

        if (responseData != null && responseData['STATUS'] == 'SUCCESS') {
          final List data = responseData['DATA'] ?? [];
          final parsed = data.map((json) => BookModel.fromJson(json)).toList();
          if (parsed.isNotEmpty) {
            _booksCache[cacheKey] = parsed;
          }
          return parsed;
        }
        return <BookModel>[];
      } catch (e) {
        print('API Error (Books): $e');
        return <BookModel>[];
      } finally {
        _inFlightRequests.remove(reqKey);
      }
    }();

    _inFlightRequests[reqKey] = future;
    return future;
  }

  // 4. Fetch Book Content / Details (In-Memory + LocalStorage Fallback Cache)
  static Future<BookDetailModel?> fetchBookDetails(int bookId) async {
    if (!kIsWeb) return null;
    if (_bookDetailsCache.containsKey(bookId)) {
      return _bookDetailsCache[bookId];
    }

    final reqKey = 'book_detail_$bookId';
    if (_inFlightRequests.containsKey(reqKey)) {
      return await _inFlightRequests[reqKey] as BookDetailModel?;
    }

    final storageKey = 'dg_book_detail_$bookId';

    final future = () async {
      try {
        final response = await _postWithRetry(
          RSUrls.book_content_data,
          data: {
            "CBT_REQUEST_DATA": {
              "PR_APP_KEY": "studyville",
              "PR_TOKEN": userToken,
              "PR_BOOK_ID": bookId,
            },
          },
        );
        var responseData = response.data;
        if (responseData is String) responseData = jsonDecode(responseData);

        if (responseData != null &&
            responseData['STATUS'] == 'SUCCESS' &&
            responseData['DATA'] != null) {
          final rawData = Map<String, dynamic>.from(responseData['DATA']);
          final parsed = BookDetailModel.fromJson(rawData);
          _bookDetailsCache[bookId] = parsed;
          try {
            web.window.localStorage.setItem(storageKey, jsonEncode(rawData));
          } catch (_) {}
          return parsed;
        }
      } catch (e) {
        print('API Error (Book Details): $e');
      } finally {
        _inFlightRequests.remove(reqKey);
      }

      // Network slow/fail fallback: agar pehle kabhi load hua tha toh cached copy dikhao
      try {
        final cachedJson = web.window.localStorage.getItem(storageKey);
        if (cachedJson != null && cachedJson.isNotEmpty) {
          final parsed = BookDetailModel.fromJson(
            Map<String, dynamic>.from(jsonDecode(cachedJson)),
          );
          _bookDetailsCache[bookId] = parsed;
          return parsed;
        }
      } catch (_) {}

      return null;
    }();

    _inFlightRequests[reqKey] = future;
    return future;
  }

  // 5. Add / Remove Favorite Content
  static Future<FavoriteResponseModel> toggleFavoriteContent({
    required int contentId,
    required String contentType,
  }) async {
    try {
      final response = await _postWithRetry(
        RSUrls.addFavourite,
        data: {
          "CBT_REQUEST_DATA": {
            "PR_APP_KEY": "studyville",
            "PR_TOKEN": userToken,
            "PR_CONTENT_TYPE": contentType.toUpperCase(),
            "PR_CONTENT_ID": contentId,
          }
        },
        maxRetries: 2,
      );
      var responseData = response.data;
      if (responseData is String) responseData = jsonDecode(responseData);

      if (responseData != null && responseData is Map) {
        return FavoriteResponseModel.fromJson(Map<String, dynamic>.from(responseData));
      }
      return FavoriteResponseModel(status: 'FAILED', message: 'Invalid response');
    } catch (e) {
      print('API Error (Favorite Toggle): $e');
      return FavoriteResponseModel(status: 'FAILED', message: 'Network Error: $e');
    }
  }

  // 6. Fetch Favorite Books / Videos
  static Future<List<FavoriteItemModel>> fetchFavoriteData({
    required String contentType,
  }) async {
    if (!kIsWeb) return [];
    try {
      final response = await _postWithRetry(
        RSUrls.getFavouriteList,
        data: {
          "CBT_REQUEST_DATA": {
            "PR_TOKEN": userToken,
            "PR_CONTENT_TYPE": contentType.toLowerCase(),
            "PR_APP_KEY": "studyville",
          },
        },
      );

      var responseData = response.data;
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData != null && responseData['STATUS'] == 'SUCCESS') {
        final List data = responseData['DATA'] ?? [];
        return data
            .map((json) => FavoriteItemModel.fromJson(
          Map<String, dynamic>.from(json),
          contentType,
        ))
            .toList();
      }
      return [];
    } catch (e) {
      print('API Error (Favorite Data - $contentType): $e');
      return [];
    }
  }

  // 7. Track User Activity
  static Future<TrackActivityResponseModel> trackUserActivity({
    required int contentId,
    required String contentType,
  }) async {
    if (!kIsWeb) {
      return TrackActivityResponseModel(status: 'SKIPPED', message: 'SSR');
    }
    try {
      final response = await _dio.post(
        RSUrls.activityAdd,
        data: {
          "CBT_REQUEST_DATA": {
            "PR_APP_KEY": "studyville",
            "PR_CONTENT_TYPE": contentType.toLowerCase(),
            "PR_CONTENT_ID": contentId,
            "PR_TOKEN": userToken,
          },
        },
      );
      var responseData = response.data;
      if (responseData is String) responseData = jsonDecode(responseData);

      if (responseData != null && responseData is Map) {
        return TrackActivityResponseModel.fromJson(Map<String, dynamic>.from(responseData));
      }
      return TrackActivityResponseModel(status: 'FAILED', message: 'Invalid response');
    } catch (e) {
      return TrackActivityResponseModel(status: 'FAILED', message: 'Network Error: $e');
    }
  }

  // 8. Fetch Recently Read Books / Videos
  static Future<List<RecentTrackItemModel>> fetchRecentTrackData({
    required String contentType,
  }) async {
    if (!kIsWeb) return [];
    try {
      final response = await _postWithRetry(
        RSUrls.getRecentDataList,
        data: {
          "CBT_REQUEST_DATA": {
            "PR_APP_KEY": "studyville",
            "PR_CONTENT_TYPE": contentType.toLowerCase(),
            "PR_TOKEN": userToken,
          },
        },
      );
      var responseData = response.data;
      if (responseData is String) responseData = jsonDecode(responseData);

      if (responseData != null && responseData['STATUS'] == 'SUCCESS') {
        final List data = responseData['DATA'] ?? [];
        return data
            .map((json) => RecentTrackItemModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();
      }
      return [];
    } catch (e) {
      print('API Error (Recent Track Data - $contentType): $e');
      return [];
    }
  }

  // 9. Send OTP
  static Future<AuthResponseModel> sendOtp(String phone) async {
    try {
      final response = await _postWithRetry(
        RSUrls.sendOtp,
        data: {
          "PR_APP_KEY": "studyville",
          "PR_PHONE_NO": phone.trim(),
          "PR_TOKEN": "",
        },
        maxRetries: 2,
      );
      var responseData = response.data;
      if (responseData is String) responseData = jsonDecode(responseData);

      if (responseData['STATUS'] == 'EXCAPTION') {
        return AuthResponseModel(
          status: 'FAILED',
          message: responseData['MESSAGE'] ?? 'Server Exception',
        );
      }
      return AuthResponseModel.fromJson(responseData);
    } catch (e) {
      print('API Error (Send OTP): $e');
      return AuthResponseModel(status: 'FAILED', message: 'Network Error');
    }
  }

  // 10. Verify OTP
  static Future<AuthResponseModel> verifyOtp(String phone, String otp) async {
    try {
      final response = await _postWithRetry(
        RSUrls.verifyOtp,
        data: {
          "PR_APP_KEY": "studyville",
          "PR_PHONE_NO": phone.trim(),
          "PR_OTP": otp.trim(),
          "PR_TOKEN": "",
        },
        maxRetries: 2,
      );
      var responseData = response.data;
      if (responseData is String) responseData = jsonDecode(responseData);

      if (responseData != null && responseData['STATUS'] == 'SUCCESS') {
        final data = responseData['DATA'];
        if (data != null && data is Map && data['PR_TOKEN'] != null) {
          userToken = data['PR_TOKEN'].toString();
        }
        return AuthResponseModel(status: 'SUCCESS', message: 'Login Done');
      } else {
        return AuthResponseModel(
          status: 'FAILED',
          message: responseData?['MESSAGE']?.toString() ?? 'Invalid OTP',
        );
      }
    } on DioException catch (dioError) {
      return AuthResponseModel(status: 'FAILED', message: "API Error: ${dioError.message}");
    } catch (e) {
      return AuthResponseModel(status: 'FAILED', message: "Crash: $e");
    }
  }

  // 11. Scan Book by QR Code (content-api/book-scan-by-qrcode)
  static Future<BookModel?> scanBookByQrCode(String qrCode) async {
    if (!kIsWeb) return null;

    // URL aaye (e.g. http://digigyan.studentadvisorbooks.in/DGBK26201150) toh sirf code nikalo
    String cleanQr = qrCode.trim();
    final uri = Uri.tryParse(cleanQr);
    if (uri != null && uri.hasScheme && uri.pathSegments.isNotEmpty) {
      cleanQr = uri.pathSegments.lastWhere(
            (s) => s.trim().isNotEmpty,
        orElse: () => cleanQr,
      );
    }

    try {
      final response = await _postWithRetry(
        RSUrls.bookScanByQrCode,
        data: {
          "CBT_REQUEST_DATA": {
            "PR_TOKEN": userToken,
            "PR_QR_CODE": cleanQr,
            "PR_APP_KEY": "studyville",
          },
        },
      );
      var responseData = response.data;
      if (responseData is String) responseData = jsonDecode(responseData);

      if (responseData != null &&
          responseData['STATUS'] == 'SUCCESS' &&
          responseData['DATA'] != null) {
        return BookModel.fromJson(
          Map<String, dynamic>.from(responseData['DATA']),
        );
      }
      return null;
    } catch (e) {
      print('API Error (QR Scan): $e');
      return null;
    }
  }
}