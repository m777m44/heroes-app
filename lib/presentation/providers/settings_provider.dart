import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/utils/prefs_service.dart';
import '../../core/utils/audio_service.dart';
import '../../core/utils/haptic_util.dart';

class SettingsProvider extends ChangeNotifier {
  int _themeMode = 0; // 0=system, 1=light, 2=dark
  String _languageCode = 'ar';
  String _countryCode = 'SA';
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _showMockLabel = true;
  bool _animationsEnabled = true;
  bool _reduceMotion = false;
  bool _lockScreenEnabled = false;
  bool _autoRefresh = true;
  int _refreshInterval = 30;
  
  SettingsProvider() {
    _loadSettings();
  }
  
  int get themeMode => _themeMode;
  String get languageCode => _languageCode;
  String get countryCode => _countryCode;
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  bool get showMockLabel => _showMockLabel;
  bool get animationsEnabled => _animationsEnabled;
  bool get reduceMotion => _reduceMotion;
  bool get lockScreenEnabled => _lockScreenEnabled;
  bool get autoRefresh => _autoRefresh;
  int get refreshInterval => _refreshInterval;
  
  ThemeMode get themeModeEnum {
    switch (_themeMode) {
      case 1: return ThemeMode.light;
      case 2: return ThemeMode.dark;
      default: return ThemeMode.system;
    }
  }
  
  Future<void> _loadSettings() async {
    _themeMode = PrefsService.getThemeMode();
    _languageCode = PrefsService.getLanguageCode();
    _countryCode = PrefsService.getCountryCode();
    _soundEnabled = PrefsService.getSoundEnabled();
    _vibrationEnabled = PrefsService.getVibrationEnabled();
    _showMockLabel = PrefsService.getShowMockLabel();
    _animationsEnabled = PrefsService.getAnimationsEnabled();
    _reduceMotion = PrefsService.getReduceMotion();
    _lockScreenEnabled = PrefsService.getLockScreenEnabled();
    _autoRefresh = PrefsService.getAutoRefresh();
    _refreshInterval = PrefsService.getRefreshInterval();
    
    // تطبيق إعدادات الصوت
    await AudioService.setMuted(!_soundEnabled);
    notifyListeners();
  }
  
  Future<void> setThemeMode(int mode) async {
    await HapticUtil.selectionClick();
    await AudioService.playTap();
    _themeMode = mode;
    await PrefsService.setThemeMode(mode);
    notifyListeners();
  }
  
  Future<void> setLanguage(String langCode, String countryCode) async {
    await HapticUtil.selectionClick();
    await AudioService.playTap();
    _languageCode = langCode;
    _countryCode = countryCode;
    await PrefsService.setLanguage(langCode, countryCode);
    notifyListeners();
  }
  
  Future<void> toggleSound() async {
    await HapticUtil.mediumImpact();
    _soundEnabled = !_soundEnabled;
    await PrefsService.setSoundEnabled(_soundEnabled);
    await AudioService.setMuted(!_soundEnabled);
    notifyListeners();
  }
  
  Future<void> setSoundEnabled(bool enabled) async {
    await HapticUtil.selectionClick();
    await AudioService.playTap();
    _soundEnabled = enabled;
    await PrefsService.setSoundEnabled(enabled);
    await AudioService.setMuted(!enabled);
    notifyListeners();
  }
  
  Future<void> toggleVibration() async {
    await HapticUtil.mediumImpact();
    await AudioService.playTap();
    _vibrationEnabled = !_vibrationEnabled;
    await PrefsService.setVibrationEnabled(_vibrationEnabled);
    notifyListeners();
  }
  
  Future<void> setVibrationEnabled(bool enabled) async {
    await HapticUtil.selectionClick();
    _vibrationEnabled = enabled;
    await PrefsService.setVibrationEnabled(enabled);
    notifyListeners();
  }
  
  Future<void> toggleShowMockLabel() async {
    await HapticUtil.selectionClick();
    await AudioService.playTap();
    _showMockLabel = !_showMockLabel;
    await PrefsService.setShowMockLabel(_showMockLabel);
    notifyListeners();
  }
  
  Future<void> toggleAnimations() async {
    await HapticUtil.selectionClick();
    await AudioService.playTap();
    _animationsEnabled = !_animationsEnabled;
    await PrefsService.setAnimationsEnabled(_animationsEnabled);
    notifyListeners();
  }
  
  Future<void> toggleReduceMotion() async {
    await HapticUtil.selectionClick();
    await AudioService.playTap();
    _reduceMotion = !_reduceMotion;
    await PrefsService.setReduceMotion(_reduceMotion);
    notifyListeners();
  }
  
  Future<void> toggleLockScreen() async {
    await HapticUtil.heavyImpact();
    await AudioService.playTap();
    _lockScreenEnabled = !_lockScreenEnabled;
    await PrefsService.setLockScreenEnabled(_lockScreenEnabled);
    notifyListeners();
  }
  
  Future<void> toggleAutoRefresh() async {
    await HapticUtil.selectionClick();
    await AudioService.playTap();
    _autoRefresh = !_autoRefresh;
    await PrefsService.setAutoRefresh(_autoRefresh);
    notifyListeners();
  }
  
  Future<void> setRefreshInterval(int minutes) async {
    await HapticUtil.selectionClick();
    await AudioService.playTap();
    _refreshInterval = minutes.clamp(5, 120);
    await PrefsService.setRefreshInterval(_refreshInterval);
    notifyListeners();
  }
  
  Future<void> resetToDefaults() async {
    await HapticUtil.heavyImpact();
    await AudioService.playTap();
    _themeMode = 0;
    _languageCode = 'ar';
    _countryCode = 'SA';
    _soundEnabled = true;
    _vibrationEnabled = true;
    _showMockLabel = true;
    _animationsEnabled = true;
    _reduceMotion = false;
    _lockScreenEnabled = false;
    _autoRefresh = true;
    _refreshInterval = 30;
    
    await PrefsService.setThemeMode(_themeMode);
    await PrefsService.setLanguage(_languageCode, _countryCode);
    await PrefsService.setSoundEnabled(_soundEnabled);
    await PrefsService.setVibrationEnabled(_vibrationEnabled);
    await PrefsService.setShowMockLabel(_showMockLabel);
    await PrefsService.setAnimationsEnabled(_animationsEnabled);
    await PrefsService.setReduceMotion(_reduceMotion);
    await PrefsService.setLockScreenEnabled(_lockScreenEnabled);
    await PrefsService.setAutoRefresh(_autoRefresh);
    await PrefsService.setRefreshInterval(_refreshInterval);
    await AudioService.setMuted(false);
    notifyListeners();
  }
}