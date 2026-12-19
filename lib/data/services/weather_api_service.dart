import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/weather_entity.dart';
import '../models/weather_model.dart';

class WeatherApiService {
  static const String _apiKey = 'YOUR_OPENWEATHER_API_KEY';
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  Future<WeatherModel> fetchWeather(String city) async {
    if (_apiKey == 'YOUR_OPENWEATHER_API_KEY') {
      await Future.delayed(const Duration(seconds: 1));
      return WeatherModel.mock();
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?q=$city&appid=$_apiKey&units=metric&lang=ar'),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return WeatherModel.fromJson(data, city);
      } else {
        throw Exception('فشل الخادم: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}