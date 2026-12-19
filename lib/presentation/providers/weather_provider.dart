import 'package:flutter/foundation.dart';
import '../../domain/entities/weather_entity.dart';
import '../../domain/usecases/get_weather_usecase.dart';

class WeatherProvider extends ChangeNotifier {
  final GetWeatherUseCase _getWeather;
  WeatherEntity? _weather;
  bool _isLoading = false;
  String? _error;

  WeatherProvider(this._getWeather);

  WeatherEntity? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadWeather(String city) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _weather = await _getWeather.execute(city);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}