import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String _geoBaseUrl = 'https://api.openweathermap.org/geo/1.0';

  final http.Client _client;
  final String? apiKey;

  WeatherService({required http.Client client, this.apiKey});

  bool get hasKey => apiKey != null && apiKey!.isNotEmpty && apiKey != 'YOUR_OPENWEATHER_API_KEY';

  Future<WeatherModel> fetchWeatherByCity(String city) async {
    if (!hasKey) {
      return _demoWeather(city: city);
    }

    try {
      final response = await _client
          .get(
            Uri.parse(
              '$_baseUrl/weather?q=$city&appid=$apiKey&units=metric&lang=ar',
            ),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final current = jsonDecode(response.body) as Map<String, dynamic>;
        final lat = (current['coord']?['lat'] as num?)?.toDouble() ?? 0.0;
        final lon = (current['coord']?['lon'] as num?)?.toDouble() ?? 0.0;
        final forecast = await fetchForecast(lat: lat, lon: lon);
        return WeatherModel.withForecast(
          currentJson: current,
          forecastJson: forecast,
          isDemo: false,
        );
      } else {
        return _demoWeather(city: city);
      }
    } catch (_) {
      return _demoWeather(city: city);
    }
  }

  Future<WeatherModel> fetchWeatherByCoords({
    required double lat,
    required double lon,
  }) async {
    if (!hasKey) {
      return _demoWeather(city: 'موقعك');
    }

    try {
      final response = await _client
          .get(
            Uri.parse(
              '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=ar',
            ),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final current = jsonDecode(response.body) as Map<String, dynamic>;
        final forecast = await fetchForecast(lat: lat, lon: lon);
        return WeatherModel.withForecast(
          currentJson: current,
          forecastJson: forecast,
          isDemo: false,
        );
      } else {
        return _demoWeather(city: 'موقعك');
      }
    } catch (_) {
      return _demoWeather(city: 'موقعك');
    }
  }

  Future<Map<String, dynamic>> fetchForecast({
    required double lat,
    required double lon,
  }) async {
    if (!hasKey) {
      return {'list': []};
    }

    try {
      final response = await _client
          .get(
            Uri.parse(
              '$_baseUrl/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=ar&cnt=40',
            ),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return {'list': []};
    } catch (_) {
      return {'list': []};
    }
  }

  Future<List<CityResult>> searchCities(String query) async {
    if (!hasKey) {
      return [
        CityResult(name: 'بغداد', country: 'IQ', lat: 33.3152, lon: 44.3661, label: 'بغداد, العراق'),
        CityResult(name: 'الموصل', country: 'IQ', lat: 36.3353, lon: 43.1189, label: 'الموصل, العراق'),
        CityResult(name: 'الرياض', country: 'SA', lat: 24.7136, lon: 46.6753, label: 'الرياض, السعودية'),
      ];
    }

    try {
      final response = await _client
          .get(
            Uri.parse(
              '$_geoBaseUrl/direct?q=$query&limit=10&appid=$apiKey',
            ),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List?;
        if (list == null) return [];
        return list.map((e) => CityResult.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<CityResult?> reverseGeocode({required double lat, required double lon}) async {
    if (!hasKey) {
      return CityResult(
        name: 'موقعك الحالي',
        country: '',
        lat: lat,
        lon: lon,
        label: 'موقعك الحالي',
      );
    }

    try {
      final response = await _client
          .get(
            Uri.parse(
              '$_geoBaseUrl/reverse?lat=$lat&lon=$lon&limit=1&appid=$apiKey',
            ),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List?;
        if (list == null || list.isEmpty) return null;
        return CityResult.fromJson(list.first as Map<String, dynamic>);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  WeatherModel _demoWeather({required String city}) {
    return WeatherModel(
      city: city,
      country: 'Demo',
      temperature: 27.5,
      feelsLike: 29.1,
      humidity: 45,
      pressure: 1013,
      windSpeed: 3.2,
      windDeg: 180,
      visibility: 10000,
      sunrise: DateTime.now().subtract(const Duration(hours: 3)).millisecondsSinceEpoch ~/ 1000,
      sunset: DateTime.now().add(const Duration(hours: 3)).millisecondsSinceEpoch ~/ 1000,
      condition: 'بيانات تجريبية',
      conditionAr: 'بيانات تجريبية',
      icon: '01d',
      isDemo: true,
      hourly: [],
      daily: [],
      lastUpdated: DateTime.now(),
    );
  }
}