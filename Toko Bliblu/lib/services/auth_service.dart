import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _keyLoggedIn   = 'logged_in';
  static const String _keyUsername   = 'current_username';
  static const String _nimPassword   = '123230187';

  static Future<bool> login(String username, String password) async {
    if (username.trim().isEmpty) return false;
    if (password != _nimPassword) return false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, true);
    await prefs.setString(_keyUsername, username.trim());
    return true;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    await prefs.remove(_keyUsername);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  static Future<String?> getCurrentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }
}
