import 'package:shared_preferences/shared_preferences.dart';

class ConfigService {
  static const String _apiUrlKey = 'api_url';
  static const String _userTokenKey = 'user_token';

  // Get API URL
  static Future<String> getApiUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_apiUrlKey) ?? '';
  }

  // Save API URL after login
  static Future<void> setApiUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiUrlKey, url);
  }

  // Check if API URL is set
  static Future<bool> isApiUrlConfigured() async {
    final url = await getApiUrl();
    return url.isNotEmpty;
  }

  // Clear on logout
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_apiUrlKey);
    await prefs.remove(_userTokenKey);
  }
}