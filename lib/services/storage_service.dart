import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static const String _keyTheme = 'theme_mode';
  static const String _keyLang = 'language';
  static const String _keyTime24 = 'time_format_24';
  static const String _keyApiKey = 'openweather_api_key';
  static const String _keyCity = 'selected_city';
  static const String _keyCountry = 'selected_country';
  static const String _keyLat = 'selected_lat';
  static const String _keyLon = 'selected_lon';

  ThemeMode get themeMode {
    final index = _prefs.getInt(_keyTheme) ?? 0;
    return index == 0 ? ThemeMode.dark : index == 1 ? ThemeMode.light : ThemeMode.system;
  }

  set themeMode(ThemeMode value) => _prefs.setInt(_keyTheme, value.index);

  Locale get locale {
    final code = _prefs.getString(_keyLang) ?? 'ar';
    return Locale(code, code == 'ar' ? 'SA' : 'US');
  }

  set locale(Locale value) => _prefs.setString(_keyLang, value.languageCode);

  bool get timeFormat24 => _prefs.getBool(_keyTime24) ?? true;

  set timeFormat24(bool value) => _prefs.setBool(_keyTime24, value);

  String? get apiKey => _prefs.getString(_keyApiKey);

  set apiKey(String? value) {
    if (value == null) {
      _prefs.remove(_keyApiKey);
    } else {
      _prefs.setString(_keyApiKey, value);
    }
  }

  String? get cityName => _prefs.getString(_keyCity);
  String? get country => _prefs.getString(_keyCountry);
  double? get lat => _prefs.getDouble(_keyLat);
  double? get lon => _prefs.getDouble(_keyLon);

  Future<void> saveCity({
    required String name,
    required String country,
    required double lat,
    required double lon,
  }) async {
    await _prefs.setString(_keyCity, name);
    await _prefs.setString(_keyCountry, country);
    await _prefs.setDouble(_keyLat, lat);
    await _prefs.setDouble(_keyLon, lon);
  }
}