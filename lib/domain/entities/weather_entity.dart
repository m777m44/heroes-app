class WeatherEntity {
  final String city;
  final double temperature;
  final String condition;
  final String iconCode;
  final bool isMock;

  const WeatherEntity({
    required this.city,
    required this.temperature,
    required this.condition,
    required this.iconCode,
    this.isMock = false,
  });
}