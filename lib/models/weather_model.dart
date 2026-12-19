import 'dart:convert';

class CityResult {
  final String name;
  final String country;
  final double lat;
  final double lon;
  final String label;

  CityResult({
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
    required this.label,
  });

  factory CityResult.fromJson(Map<String, dynamic> json) {
    final name = json['name'] ?? '';
    final country = json['country'] ?? '';
    final lat = (json['lat'] as num?)?.toDouble() ?? 0.0;
    final lon = (json['lon'] as num?)?.toDouble() ?? 0.0;
    return CityResult(
      name: name,
      country: country,
      lat: lat,
      lon: lon,
      label: '$name, $country',
    );
  }
}

class ForecastHour {
  final DateTime time;
  final double temp;
  final String icon;
  final double pop;

  ForecastHour({
    required this.time,
    required this.temp,
    required this.icon,
    required this.pop,
  });

  factory ForecastHour.fromJson(Map<String, dynamic> json) {
    final dt = (json['dt'] as num?)?.toInt() ?? 0;
    final temp = (json['main']?['temp'] as num?)?.toDouble() ?? 0.0;
    final icon = json['weather']?[0]?['icon'] ?? '01d';
    final pop = (json['pop'] as num?)?.toDouble() ?? 0.0;
    return ForecastHour(
      time: DateTime.fromMillisecondsSinceEpoch(dt * 1000),
      temp: temp,
      icon: icon,
      pop: pop,
    );
  }
}

class ForecastDaily {
  final DateTime date;
  final double tempMin;
  final double tempMax;
  final String icon;
  final double pop;
  final String dayName;

  ForecastDaily({
    required this.date,
    required this.tempMin,
    required this.tempMax,
    required this.icon,
    required this.pop,
    required this.dayName,
  });
}

class WeatherModel {
  final String city;
  final String country;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double pressure;
  final double windSpeed;
  final int windDeg;
  final int visibility;
  final int sunrise;
  final int sunset;
  final String condition;
  final String conditionAr;
  final String icon;
  final bool isDemo;
  final List<ForecastHour> hourly;
  final List<ForecastDaily> daily;
  final DateTime lastUpdated;

  WeatherModel({
    required this.city,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.pressure,
    required this.windSpeed,
    required this.windDeg,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
    required this.condition,
    required this.conditionAr,
    required this.icon,
    required this.isDemo,
    required this.hourly,
    required this.daily,
    required this.lastUpdated,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json, {bool isDemo = false}) {
    final weather = json['weather']?[0] ?? {};
    final main = json['main'] ?? {};
    final wind = json['wind'] ?? {};
    final sys = json['sys'] ?? {};

    return WeatherModel(
      city: json['name'] ?? '',
      country: sys['country'] ?? '',
      temperature: (main['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (main['feels_like'] as num?)?.toDouble() ?? 0.0,
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      pressure: (main['pressure'] as num?)?.toDouble() ?? 0.0,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      windDeg: (wind['deg'] as num?)?.toInt() ?? 0,
      visibility: json['visibility'] as int? ?? 0,
      sunrise: sys['sunrise'] as int? ?? 0,
      sunset: sys['sunset'] as int? ?? 0,
      condition: weather['description'] ?? '',
      conditionAr: weather['description'] ?? '',
      icon: weather['icon'] ?? '01d',
      isDemo: isDemo,
      hourly: [],
      daily: [],
      lastUpdated: DateTime.now(),
    );
  }

  factory WeatherModel.withForecast({
    required Map<String, dynamic> currentJson,
    required Map<String, dynamic> forecastJson,
    bool isDemo = false,
  }) {
    final base = WeatherModel.fromJson(currentJson, isDemo: isDemo);

    final list = forecastJson['list'] as List? ?? [];
    final hourly =
        list.take(24).map((e) => ForecastHour.fromJson(e as Map<String, dynamic>)).toList();

    final Map<DateTime, List<Map<String, dynamic>>> byDay = {};
    for (final item in list) {
      final map = item as Map<String, dynamic>;
      final dt = (map['dt'] as num?)?.toInt() ?? 0;
      final date = DateTime.fromMillisecondsSinceEpoch(dt * 1000);
      final day = DateTime(date.year, date.month, date.day);
      byDay.putIfAbsent(day, () => []).add(map);
    }

    final daily = <ForecastDaily>[];
    final sortedDays = byDay.keys.toList()..sort();
    for (final day in sortedDays.take(7)) {
      final items = byDay[day] ?? [];
      if (items.isEmpty) continue;
      double min = double.infinity;
      double max = double.infinity * -1;
      String icon = '01d';
      double pop = 0;
      for (final item in items) {
        final tMin = (item['main']?['temp_min'] as num?)?.toDouble();
        final tMax = (item['main']?['temp_max'] as num?)?.toDouble();
        if (tMin != null && tMin < min) min = tMin;
        if (tMax != null && tMax > max) max = tMax;
        final i = item['weather']?[0]?['icon'];
        if (i != null) icon = i.toString();
        final p = (item['pop'] as num?)?.toDouble();
        if (p != null && p > pop) pop = p;
      }
      if (min == double.infinity) min = 0;
      if (max == double.infinity * -1) max = 0;

      daily.add(
        ForecastDaily(
          date: day,
          tempMin: min,
          tempMax: max,
          icon: icon,
          pop: pop,
          dayName: DateFormat.EEEE('ar_SA').format(day),
        ),
      );
    }

    return WeatherModel(
      city: base.city,
      country: base.country,
      temperature: base.temperature,
      feelsLike: base.feelsLike,
      humidity: base.humidity,
      pressure: base.pressure,
      windSpeed: base.windSpeed,
      windDeg: base.windDeg,
      visibility: base.visibility,
      sunrise: base.sunrise,
      sunset: base.sunset,
      condition: base.condition,
      conditionAr: base.conditionAr,
      icon: base.icon,
      isDemo: isDemo,
      hourly: hourly,
      daily: daily,
      lastUpdated: base.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'city': city,
      'country': country,
      'temperature': temperature,
      'feelsLike': feelsLike,
      'humidity': humidity,
      'pressure': pressure,
      'windSpeed': windSpeed,
      'windDeg': windDeg,
      'visibility': visibility,
      'sunrise': sunrise,
      'sunset': sunset,
      'condition': condition,
      'conditionAr': conditionAr,
      'icon': icon,
      'isDemo': isDemo,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory WeatherModel.fromJsonMap(Map<String, dynamic> json) {
    return WeatherModel(
      city: json['city'] ?? '',
      country: json['country'] ?? '',
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (json['feelsLike'] as num?)?.toDouble() ?? 0.0,
      humidity: (json['humidity'] as num?)?.toInt() ?? 0,
      pressure: (json['pressure'] as num?)?.toDouble() ?? 0.0,
      windSpeed: (json['windSpeed'] as num?)?.toDouble() ?? 0.0,
      windDeg: (json['windDeg'] as num?)?.toInt() ?? 0,
      visibility: (json['visibility'] as num?)?.toInt() ?? 0,
      sunrise: (json['sunrise'] as num?)?.toInt() ?? 0,
      sunset: (json['sunset'] as num?)?.toInt() ?? 0,
      condition: json['condition'] ?? '',
      conditionAr: json['conditionAr'] ?? '',
      icon: json['icon'] ?? '01d',
      isDemo: json['isDemo'] ?? false,
      hourly: [],
      daily: [],
      lastUpdated: DateTime.tryParse(json['lastUpdated'] ?? '') ?? DateTime.now(),
    );
  }
}