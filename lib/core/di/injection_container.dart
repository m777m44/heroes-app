import '../../data/repositories/weather_repository_impl.dart';
import '../../data/services/weather_api_service.dart';
import '../../domain/usecases/get_weather_usecase.dart';

class InjectionContainer {
  static final WeatherApiService weatherApiService = WeatherApiService();
  static final WeatherRepositoryImpl weatherRepository =
      WeatherRepositoryImpl(weatherApiService);
  static final GetWeatherUseCase getWeatherUseCase =
      GetWeatherUseCase(weatherRepository);
}