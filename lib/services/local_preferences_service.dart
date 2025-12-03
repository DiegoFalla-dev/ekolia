import 'package:shared_preferences/shared_preferences.dart';

class LocalPreferencesService {
  static const _guestNameKey = 'guest_name';
  static const _themeModeKey = 'theme_mode';
  static const _localeKey = 'locale_code';

  Future<void> saveGuestName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_guestNameKey, name);
  }

  Future<String?> getGuestName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_guestNameKey);
  }

  Future<void> clearGuest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_guestNameKey);
  }

  // Theme
  Future<void> saveThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode);
  }

  Future<String?> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey);
  }

  // Locale
  Future<void> saveLocaleCode(String? code) async {
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.remove(_localeKey);
    } else {
      await prefs.setString(_localeKey, code);
    }
  }

  Future<String?> getLocaleCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localeKey);
  }
}
