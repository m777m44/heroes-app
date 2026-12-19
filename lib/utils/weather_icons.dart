import 'package:flutter/material.dart';

IconData weatherIcon(String code) {
  switch (code) {
    case '01d':
      return Icons.wb_sunny;
    case '01n':
      return Icons.brightness_5;
    case '02d':
      return Icons.wb_sunny_outlined;
    case '02n':
      return Icons.wb_sunny_outlined;
    case '03d':
    case '03n':
    case '04d':
    case '04n':
      return Icons.cloud;
    case '09d':
    case '09n':
    case '10d':
    case '10n':
      return Icons.grain;
    case '11d':
    case '11n':
      return Icons.thunderstorm;
    case '13d':
    case '13n':
      return Icons.ac_unit;
    case '50d':
    case '50n':
      return Icons.cloud_queue;
    default:
      return Icons.wb_sunny;
  }
}