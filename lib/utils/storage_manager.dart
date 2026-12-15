import 'package:shared_preferences/shared_preferences.dart';

class StorageManager {
  StorageManager._();

  static const tokenKey = 'auth_token';

  static Future<SharedPreferencesWithCache> get _prefs =>
      SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {tokenKey},
        ),
      );

  static Future<void> set(String key, String value) async {
    final prefs = await _prefs;
    await prefs.setString(key, value);
  }

  static Future<String?> get(String key) async {
    final prefs = await _prefs;
    return prefs.getString(key);
  }

  static Future<void> remove(String key) async {
    final prefs = await _prefs;
    await prefs.remove(key);
  }
}



/*
await StorageManager.set(StorageManager.tokenKey, token);
final token = await StorageManager.get(StorageManager.tokenKey);
await StorageManager.remove(StorageManager.tokenKey);

*/