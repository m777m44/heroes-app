import '../../domain/entities/weather_entity.dart';
import '../../domain/repositories/weather_repository.dart';
import '../models/weather_model.dart';
import '../services/weather_api_service.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherApiService apiService;
  WeatherRepositoryImpl(this.apiService);

  @override
  Future<WeatherEntity> getWeather(String city) async {
    final model = await apiService.fetchWeather(city);
    return model.toEntity();
  }
}