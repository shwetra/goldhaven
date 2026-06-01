import 'package:shared_preferences/shared_preferences.dart';
import '../constants/storage_keys.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> setToken(String token) async {
    await _prefs?.setString(StorageKeys.token, token);
  }

  static String? getToken() {
    return _prefs?.getString(StorageKeys.token);
  }

  static Future<void> setPlayer(String playerJson) async {
    await _prefs?.setString(StorageKeys.player, playerJson);
  }

  static String? getPlayer() {
    return _prefs?.getString(StorageKeys.player);
  }

  static Future<void> clearAll() async {
    await _prefs?.clear();
  }

  static Future<void> removeToken() async {
    await _prefs?.remove(StorageKeys.token);
  }

  static Future<void> removePlayer() async {
    await _prefs?.remove(StorageKeys.player);
  }
}
