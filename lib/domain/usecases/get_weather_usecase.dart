import '../entities/weather_entity.dart';
import '../repositories/weather_repository.dart';

class GetWeatherUseCase {
  final WeatherRepository repository;
  GetWeatherUseCase(this.repository);

  Future<WeatherEntity> execute(String city) async {
    return repository.getWeather(city);
  }
}