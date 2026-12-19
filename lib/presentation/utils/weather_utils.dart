import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class WeatherUtils {
  static IconData getWeatherIcon(String code) {
    switch (code) {
      case '01d':
        return Icons.wb_sunny_rounded;
      case '01n':
        return Icons.nightlight_round;
      case '02d':
        return Icons.wb_sunny_outlined;
      case '02n':
        return Icons.cloud_queue_rounded;
      case '03d':
      case '03n':
        return Icons.cloud_rounded;
      case '04d':
      case '04n':
        return Icons.cloud_outlined;
      case '09d':
      case '09n':
        return Icons.grain_rounded;
      case '10d':
        return Icons.beach_access_rounded;
      case '10n':
        return Icons.nights_stay_rounded;
      case '11d':
      case '11n':
        return Icons.thunderstorm_rounded;
      case '13d':
      case '13n':
        return Icons.ac_unit_rounded;
      case '50d':
      case '50n':
        return Icons.foggy_rounded;
      default:
        return Icons.wb_sunny_rounded;
    }
  }
  
  static Color getWeatherColor(String code, bool isDark) {
    switch (code) {
      case '01d':
        return AppColors.sunnyColor;
      case '01n':
        return AppColors.accent;
      case '02d':
      case '02n':
        return AppColors.accentLight;
      case '03d':
      case '03n':
      case '04d':
      case '04n':
        return AppColors.cloudyColor;
      case '09d':
      case '09n':
      case '10d':
      case '10n':
        return AppColors.rainyColor;
      case '11d':
      case '11n':
        return AppColors.stormyColor;
      case '13d':
      case '13n':
        return AppColors.snowyColor;
      case '50d':
      case '50n':
        return AppColors.foggyColor;
      default:
        return isDark ? AppColors.primary : AppColors.primaryDark;
    }
  }
  
  static List<Color> getWeatherGradient(String code, bool isDark) {
    final color = getWeatherColor(code, isDark);
    return [
      color,
      color.withOpacity(0.7),
      color.withOpacity(0.4),
    ];
  }
  
  static String formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
  
  static String formatDate(DateTime date, String locale) {
    final monthsAr = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    final monthsEn = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final daysAr = [
      'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'
    ];
    final daysEn = [
      'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'
    ];
    
    final isArabic = locale.startsWith('ar');
    final months = isArabic ? monthsAr : monthsEn;
    final days = isArabic ? daysAr : daysEn;
    
    return '${days[date.weekday % 7]}، ${date.day} ${months[date.month - 1]} ${date.year}';
  }
}