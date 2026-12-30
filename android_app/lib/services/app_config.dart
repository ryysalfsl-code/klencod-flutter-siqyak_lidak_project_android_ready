import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const _key = 'api_base_url';
  static const defaultBaseUrl = 'https://YOUR-SERVER-DOMAIN';

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) ?? defaultBaseUrl;
  }

  static Future<void> setBaseUrl(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, value.trim().replaceAll(RegExp(r'/$'), ''));
  }
}
