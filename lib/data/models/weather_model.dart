import '../../domain/entities/weather_entity.dart';

class WeatherModel {
  final String city;
  final double temperature;
  final String condition;
  final String iconCode;
  final bool isMock;

  WeatherModel({
    required this.city,
    required this.temperature,
    required this.condition,
    required this.iconCode,
    this.isMock = false,
  });

  factory WeatherModel.mock() => const WeatherModel(
        city: 'الرياض',
        temperature: 28.5,
        condition: 'مشمس',
        iconCode: '01d',
        isMock: true,
      );

  factory WeatherModel.fromJson(Map<String, dynamic> json, String city) {
    return WeatherModel(
      city: json['name'] ?? city,
      temperature: (json['main']['temp'] as num).toDouble(),
      condition: json['weather'][0]['description'] ?? 'غير محدد',
      iconCode: json['weather'][0]['icon'] ?? '01d',
      isMock: false,
    );
  }

  WeatherEntity toEntity() {
    return WeatherEntity(
      city: city,
      temperature: temperature,
      condition: condition,
      iconCode: iconCode,
      isMock: isMock,
    );
  }
}