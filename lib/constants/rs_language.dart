
class RSLanguage {
  static String currentLocale = 'en_US';

  static final Map<String, Map<String, String>> keys = {
    'en_US': {
      'email_hint': 'Email',
      'internet_exception': "We're unable to show results.\nPlease check your data\nconnection.",
      'general_exception': "We're unable to process your request.\n Please try again",
      'welcome_back': 'Welcome\nBack',
      'login': 'Login',
      'password_hint': 'Password',
    },
    'ur_PK': {
      'email_hint': 'asدسسدفاسف',
    },
  };

  static String translate(String key) {
    final localeMap = keys[currentLocale] ?? keys['en_US'];

    return localeMap?[key] ?? key;
  }

  static void changeLocale(String newLocale) {
    if (keys.containsKey(newLocale)) {
      currentLocale = newLocale;
    }
  }
}

extension TransExt on String {
  String get tr {
    return RSLanguage.translate(this);
  }
}