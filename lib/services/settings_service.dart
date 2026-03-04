import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _themeKey = 'theme_mode';
  static const String _localeKey = 'locale_code';

  final SharedPreferences _prefs;

  SettingsService(this._prefs);

  String get themeMode => _prefs.getString(_themeKey) ?? 'light';
  
  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(_themeKey, mode);
  }

  String get localeCode => _prefs.getString(_localeKey) ?? 'en';

  Future<void> setLocaleCode(String code) async {
    await _prefs.setString(_localeKey, code);
  }
}
