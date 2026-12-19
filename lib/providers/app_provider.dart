import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';

class AppProvider extends ChangeNotifier {
  final StorageService _storage;
  final WeatherService _weather;
  final LocationService _location;

  ThemeMode _themeMode = ThemeMode.dark;
  Locale _locale = const Locale('ar', 'SA');
  bool _timeFormat24 = true;
  String? _apiKey;

  WeatherModel? _weather;
  bool _isLoading = false;
  String? _error;

  String? _cityName;
  String? _country;
  double? _lat;
  double? _lon;

  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  AppProvider(SharedPreferences prefs)
      : _storage = StorageService(prefs),
        _weather = WeatherService(client: http.Client(), apiKey: null),
        _location = LocationService() {
    _themeMode = _storage.themeMode;
    _locale = _storage.locale;
    _timeFormat24 = _storage.timeFormat24;
    _apiKey = _storage.apiKey;
    _weather = WeatherService(client: http.Client(), apiKey: _apiKey);
    _cityName = _storage.cityName;
    _country = _storage.country;
    _lat = _storage.lat;
    _lon = _storage.lon;

    _startClock();

    if (_cityName != null && _cityName!.isNotEmpty) {
      _loadSavedCity();
    } else {
      _detectLocation();
    }
  }

  http.Client get httpClient => http.Client();

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get timeFormat24 => _timeFormat24;
  String? get apiKey => _apiKey;

  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isDemo => _weather?.isDemo ?? false;

  String? get cityName => _cityName;
  String? get country => _country;
  double? get lat => _lat;
  double? get lon => _lon;

  String get formattedTime {
    if (_timeFormat24) {
      return DateFormat.Hm(_locale.languageCode).format(_now);
    }
    return DateFormat.jm(_locale.languageCode).format(_now);
  }

  String get formattedDate {
    return DateFormat.yMMMMd(_locale.languageCode).format(_now);
  }

  String get formattedDay {
    return DateFormat.EEEE(_locale.languageCode).format(_now);
  }

  void _startClock() {
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      notifyListeners();
    });
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    _storage.themeMode = mode;
    notifyListeners();
  }

  Future<void> setLanguage(Locale locale) async {
    _locale = locale;
    _storage.locale = locale;
    notifyListeners();
  }

  Future<void> setTimeFormat24(bool value) async {
    _timeFormat24 = value;
    _storage.timeFormat24 = value;
    notifyListeners();
  }

  Future<void> setApiKey(String? key) async {
    _apiKey = key;
    _storage.apiKey = key;
    _weather = WeatherService(client: http.Client(), apiKey: key);
    notifyListeners();
    await refreshWeather();
  }

  Future<void> selectCity({
    required String name,
    required String country,
    required double lat,
    required double lon,
  }) async {
    _cityName = name;
    _country = country;
    _lat = lat;
    _lon = lon;
    await _storage.saveCity(name: name, country: country, lat: lat, lon: lon);
    notifyListeners();
    await refreshWeather();
  }

  Future<void> refreshWeather() async {
    if (_lat == null || _lon == null) {
      _error = 'لم يتم تحديد موقع';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _weather.fetchWeatherByCoords(
        lat: _lat!,
        lon: _lon!,
      );
      _weather = data;
    } catch (e) {
      _error = 'فشل تحميل بيانات الطقس: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadSavedCity() async {
    if (_cityName == null || _lat == null || _lon == null) return;
    _isLoading = true;
    notifyListeners();
    await refreshWeather();
  }

  Future<void> _detectLocation() async {
    try {
      final position = await _location.getCurrentPosition();
      if (position != null) {
        _lat = position.latitude;
        _lon = position.longitude;
        final result = await _weather.reverseGeocode(
          lat: position.latitude,
          lon: position.longitude,
        );
        if (result != null) {
          await selectCity(
            name: result.name,
            country: result.country,
            lat: result.lat,
            lon: result.lon,
          );
        } else {
          await refreshWeather();
        }
      } else {
        _error = 'تعذر تفعيل خدمة الموقع';
        notifyListeners();
      }
    } catch (e) {
      _error = 'خطأ في تحديد الموقع: $e';
      notifyListeners();
    }
  }

  Future<void> useCurrentLocation() async {
    await _detectLocation();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }
}
