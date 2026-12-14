class UserSession {
  static String _token = "e3290e08-a0ba-4d49-9e33-0d1a0abd9a80";
  static void setToken(String newToken) {
    _token = newToken;
  }
  static String get token => _token;
}