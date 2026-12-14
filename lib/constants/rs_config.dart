import 'package:jaspr/jaspr.dart';

abstract class RSMessage {
  static String get permissionDenied => "Please allow required permissions \nor\n go to setting to accept it manually";
  static String get getNoInternetMsg => "Internet not available....";
  static String get pleaseTryAgain => "Please try again after sometime";
}

abstract class RSConfig {
  static String get mobileWebCode => "M";
  static String get geocodeAPI => "AIzaSyB33w_AzFjnqADu8tROxBLmLXVzuRrFs4g";
  static DateTime get _releaseDate => DateTime(2022, 07, 07);
  static DateTime get expectedDate => _releaseDate.add(const Duration(days: 14));

  static String get appVersionDisplay =>
      "${_releaseDate.year}${_releaseDate.month > 9 ? _releaseDate.month : "0${_releaseDate.month}"}${_releaseDate.day > 9 ? _releaseDate.day : "0${_releaseDate.day}"}";

  static final String _playStoreURL =
      "https://play.google.com/store/apps/details?id=com.reospark.workobservers";
  static final String _appStoreURL =
      "https://apps.apple.com/ae/app/codebright/id1562996802";
  static String get appUpdateURL => _playStoreURL;

  static String get userDefaultPin => "-1";
  static String get defaultCompanyCode => kDebugMode ? "demotest" : "testing";
  static String get defaultDisplayCompanyCode => "Reospark";
}

class MenuCode {
  static String get masterCode => 'CBT_MASTER';
  static String get inventoryCode => 'CBT_INVENTORY';
  static String get commonCode => 'CBT_COMMON';
  static String get portfolioCode => 'CBT_PORTFOLIO';
  static String get publicationCode => 'CBT_PUBLICATION_ENGINE';
  static String get teleSaleCode => 'CBT_TELLE_SALES';
  static String get reportCode => 'CBT_REPORT';
  static String get settingCode => 'CBT_SETTING';
  static String get payrollCode => 'CBT_PAYROLL';
  static String get masterLead => 'CBT_MASTER_LEAD';
}