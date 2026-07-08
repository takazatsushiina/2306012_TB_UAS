import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userRoleKey = 'user_role';
  static const String _userIdKey = 'user_id';
  static const String _darkModeKey = 'dark_mode';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get _instance {
    if (_prefs == null) {
      throw Exception('TokenStorage belum diinisialisasi. Panggil init() dulu.');
    }
    return _prefs!;
  }

  // Access Token
  static Future<void> saveAccessToken(String token) async {
    await _instance.setString(_accessTokenKey, token);
  }

  static String? getAccessToken() {
    return _instance.getString(_accessTokenKey);
  }

  // Refresh Token
  static Future<void> saveRefreshToken(String token) async {
    await _instance.setString(_refreshTokenKey, token);
  }

  static String? getRefreshToken() {
    return _instance.getString(_refreshTokenKey);
  }

  // User Role
  static Future<void> saveUserRole(String role) async {
    await _instance.setString(_userRoleKey, role);
  }

  static String? getUserRole() {
    return _instance.getString(_userRoleKey);
  }

  // User ID
  static Future<void> saveUserId(String id) async {
    await _instance.setString(_userIdKey, id);
  }

  static String? getUserId() {
    return _instance.getString(_userIdKey);
  }

  // Dark Mode
  static Future<void> saveDarkMode(bool isDark) async {
    await _instance.setBool(_darkModeKey, isDark);
  }

  static bool getDarkMode() {
    return _instance.getBool(_darkModeKey) ?? false;
  }

  // Clear all auth data
  static Future<void> clearAuth() async {
    await _instance.remove(_accessTokenKey);
    await _instance.remove(_refreshTokenKey);
    await _instance.remove(_userRoleKey);
    await _instance.remove(_userIdKey);
  }

  // Check if logged in
  static bool isLoggedIn() {
    return getAccessToken() != null && getAccessToken()!.isNotEmpty;
  }

  // Check if admin
  static bool isAdmin() {
    return getUserRole() == 'admin';
  }
}
