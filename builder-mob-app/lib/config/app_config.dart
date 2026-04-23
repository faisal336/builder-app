import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String appName = 'Builder ERP';
  static const String appNameUr = 'بلڈر ای آر پی';

  // Default API URL — can be changed from login screen
  static const String defaultBaseUrl = 'https://builder-app.fai-box.online/api';
  static const String baseUrlKey = 'api_base_url';

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String pinKey = 'user_pin';
  static const String localeKey = 'app_locale';
  static const String offlineQueueKey = 'offline_queue';

  // Sync settings
  static const int syncIntervalMinutes = 5;
  static const int maxOfflineQueueSize = 500;

  // PIN settings
  static const int pinLength = 4;

  // --- Dynamic Base URL ---
  static String _baseUrl = defaultBaseUrl;

  static String get baseUrl => _baseUrl;

  static Future<void> loadBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(baseUrlKey) ?? defaultBaseUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    _baseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(baseUrlKey, url);
  }

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(baseUrlKey) ?? defaultBaseUrl;
  }
}
