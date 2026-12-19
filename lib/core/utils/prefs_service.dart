import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static SharedPreferences? _prefs;
  static const String _keyCity = 'selected_city';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyLanguage = 'language_code';
  static const String _keyCountry = 'country_code';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyVibrationEnabled = 'vibration_enabled';
  static const String _keyLastWeatherUpdate = 'last_weather_update';
  static const String _keyCachedWeather = 'cached_weather';
  static const String _keyShowMockLabel = 'show_mock_label';
  static const String _keyAnimationsEnabled = 'animations_enabled';
  static const String _keyReduceMotion = 'reduce_motion';
  static const String _keyLockScreenEnabled = 'lock_screen_enabled';
  static const String _keyAutoRefresh = 'auto_refresh';
  static const String _keyRefreshInterval = 'refresh_interval';
  
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw StateError('PrefsService not initialized. Call init() first.');
    }
    return _prefs!;
  }
  
  // المدينة
  static String getCity() => prefs.getString(_keyCity) ?? AppStrings.city;
  static Future<bool> setCity(String city) => prefs.setString(_keyCity, city);
  
  // الثيم
  static int getThemeMode() => prefs.getInt(_keyThemeMode) ?? 0; // 0=system, 1=light, 2=dark
  static Future<bool> setThemeMode(int mode) => prefs.setInt(_keyThemeMode, mode);
  
  // اللغة
  static String getLanguageCode() => prefs.getString(_keyLanguage) ?? 'ar';
  static String getCountryCode() => prefs.getString(_keyCountry) ?? 'SA';
  static Future<bool> setLanguage(String langCode, String countryCode) async {
    await prefs.setString(_keyLanguage, langCode);
    return prefs.setString(_keyCountry, countryCode);
  }
  
  // الصوت
  static bool getSoundEnabled() => prefs.getBool(_keySoundEnabled) ?? true;
  static Future<bool> setSoundEnabled(bool enabled) => prefs.setBool(_keySoundEnabled, enabled);
  
  // الاهتزاز
  static bool getVibrationEnabled() => prefs.getBool(_keyVibrationEnabled) ?? true;
  static Future<bool> setVibrationEnabled(bool enabled) => prefs.setBool(_keyVibrationEnabled, enabled);
  
  // آخر تحديث للطقس
  static DateTime? getLastWeatherUpdate() {
    final timestamp = prefs.getInt(_keyLastWeatherUpdate);
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }
  static Future<bool> setLastWeatherUpdate(DateTime time) => prefs.setInt(_keyLastWeatherUpdate, time.millisecondsSinceEpoch);
  
  // الطقس المخزن
  static String? getCachedWeather() => prefs.getString(_keyCachedWeather);
  static Future<bool> setCachedWeather(String json) => prefs.setString(_keyCachedWeather, json);
  
  // إظهار تسمية البيانات المحاكاة
  static bool getShowMockLabel() => prefs.getBool(_keyShowMockLabel) ?? true;
  static Future<bool> setShowMockLabel(bool show) => prefs.setBool(_keyShowMockLabel, show);
  
  // الرسوم المتحركة
  static bool getAnimationsEnabled() => prefs.getBool(_keyAnimationsEnabled) ?? true;
  static Future<bool> setAnimationsEnabled(bool enabled) => prefs.setBool(_keyAnimationsEnabled, enabled);
  
  // تقليل الحركة
  static bool getReduceMotion() => prefs.getBool(_keyReduceMotion) ?? false;
  static Future<bool> setReduceMotion(bool reduce) => prefs.setBool(_keyReduceMotion, reduce);
  
  // شاشة القفل
  static bool getLockScreenEnabled() => prefs.getBool(_keyLockScreenEnabled) ?? false;
  static Future<bool> setLockScreenEnabled(bool enabled) => prefs.setBool(_keyLockScreenEnabled, enabled);
  
  // التحديث التلقائي
  static bool getAutoRefresh() => prefs.getBool(_keyAutoRefresh) ?? true;
  static Future<bool> setAutoRefresh(bool enabled) => prefs.setBool(_keyAutoRefresh, enabled);
  
  // فترة التحديث (بالدقائق)
  static int getRefreshInterval() => prefs.getInt(_keyRefreshInterval) ?? 30;
  static Future<bool> setRefreshInterval(int minutes) => prefs.setInt(_keyRefreshInterval, minutes);
  
  // مسح جميع البيانات
  static Future<bool> clearAll() => prefs.clear();
}