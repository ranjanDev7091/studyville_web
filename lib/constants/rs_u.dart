abstract class RSUrls {
  static String cbtBaseUrl(String cbtApi) =>
      // "http://127.0.0.1:8000/$cbtApi";
  // "https://study-ville.digigyanonline.in/$cbtApi";
  // "https://study-ville.digigyanonline.in/$cbtApi";
  //"https://apis.tlmate.com/$cbtApi";
 "https://test-apis.tlmate.com/$cbtApi";

  static String baseUrl(String endPoint) => cbtBaseUrl("api/$endPoint");

  static String baseUrl1(String endPoint) => cbtBaseUrl("outer/$endPoint");

  static String base_url_web(String endPoint) => cbtBaseUrl(endPoint);

  static String base_url_web1(String endPoint) => cbtBaseUrl(endPoint);

  static String base_url_web_form(String endPoint, {
    String employeeID = "",
    String formID = "",
  }) =>
      formID.isEmpty && employeeID.isEmpty
          ? cbtBaseUrl("form/$endPoint")
          : formID.isEmpty
          ? cbtBaseUrl("$endPoint/$employeeID")
          : cbtBaseUrl("$endPoint$employeeID/$formID");

  static String get login => base_url_web("master-api/user-login");

  static String get fileUpload => base_url_web("common-api/file-data-upload");

  static String get profilelist =>
      base_url_web("master-api/user-profile-detail");

  static String get profilelistSave =>
      base_url_web("master-api/user-profile-update");

  static String get menu_list => base_url_web("master-api/user-menu-list");

  static String get dash_list => base_url_web("home-api/home-data");

  static String get dash_list1 => base_url_web("home-api/lms-training-data");

  static String get menuListData => base_url_web("common-api/menu-list");

  static String get sendOtp => cbtBaseUrl("master-api/login-with-otp");

  static String get verifyOtp => cbtBaseUrl("master-api/login-with-otp");

  static String get register => cbtBaseUrl("account-api/user-register");

  static String get submitTestList =>
      cbtBaseUrl("exam-api/save-test-attempt-data");

  static String get masterControl => cbtBaseUrl("master-api/master-control");

  static String get checkTrainingCON =>
      cbtBaseUrl("training-api/check-training-completed-or-not");

  static String get documentVeryfy =>
      cbtBaseUrl("master-api/check-employee-document");
  static String outlate_tagging = cbtBaseUrl("master-api/check-outlet-tagging");

  // static String get activityAdd => cbtBaseUrl("mobile-api/user-activity-add");
  static String get activityAdd => cbtBaseUrl("content-api/track-user-activity");

  static String get viewData => cbtBaseUrl("mobile-api/view-data-add");

  static String get userProfile => cbtBaseUrl("master-api/user-profile");

  static String get updateProfile =>
      cbtBaseUrl("master-api/profile-update");

  // content-api/recent-track-data

  static String get activityList => cbtBaseUrl("mobile-api/user-activity-list");
  // static String get activityList => cbtBaseUrl("content-api/track-user-activity");

  static String get addFavourite => base_url_web("content-api/favorite-content-add");
  static String get getFavouriteList => base_url_web("content-api/favorite-data");
  static String get getRecentDataList => base_url_web("content-api/recent-track-data");
  static String get  bookScanByQrCode => base_url_web("content-api/book-scan-by-qrcode");

  static String get reportFormSubmit =>
      base_url_web("mobile-api/issue-report-add");


  static String get getIssueList =>
      base_url_web("mobile-api/issue-report-list");

  static String get bookActivityData =>
      base_url_web("mobile-api/book-activity-data");

  static String get addBookmark => base_url_web("mobile-api/activity-bookmark");

  static String get bookmarkList =>
      base_url_web("mobile-api/activity-bookmark-list");

  static String get addActivityFeedback =>
      base_url_web("mobile-api/activity-feedback");

  static String get getActivityLink =>
      base_url_web("mobile-api/get-shareable-activity-link");

  static String get sendActivityLink =>
      base_url_web("mobile-api/share-activity-link");

  static String get book_list => cbtBaseUrl("content-api/books-list");

  // static String get categoryList => cbtBaseUrl("mobile-api/categories");
  static String get categoryList => cbtBaseUrl("content-api/categories-list");

  static String get classList => cbtBaseUrl("content-api/classes-list");
  static String get book_content_data => cbtBaseUrl("content-api/book-content-data");
  static String get check_app_update => cbtBaseUrl("content-api/check-app-version");
  // static String get tg_list => cbtBaseUrl("content-api/book-list-with-content");
  // static String get tg_list => cbtBaseUrl("content-api/categories-list");
  static String get tg_list => cbtBaseUrl("content-api/categories-list");
  static String get tg_validate => cbtBaseUrl("content-api/tg-validation");
}
