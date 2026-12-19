import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../screens/city_search_screen.dart';
import '../screens/lock_screen_preview.dart';
import '../screens/settings_screen.dart';
import '../utils/weather_icons.dart';
import '../widgets/analog_clock.dart';
import '../widgets/daily_forecast.dart';
import '../widgets/glass_card.dart';
import '../widgets/hourly_forecast.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  Color _backgroundStart(AppProvider p) {
    if (p.weather == null) return const Color(0xFF0B0F19);
    final icon = p.weather!.icon;
    switch (icon.substring(0, 2)) {
      case '01': // clear
        return const Color(0xFF1a2a3a);
      case '02': // few clouds
        return const Color(0xFF203042);
      case '03':
      case '04': // clouds
        return const Color(0xFF1f2937);
      case '09':
      case '10': // rain
        return const Color(0xFF0f172a);
      case '11': // thunder
        return const Color(0xFF1e1b4b);
      case '13': // snow
        return const Color(0xFF1e293b);
      case '50': // mist
        return const Color(0xFF2d3436);
      default:
        return const Color(0xFF0B0F19);
    }
  }

  Color _backgroundEnd(AppProvider p) {
    if (p.weather == null) return const Color(0xFF0B0F19);
    final icon = p.weather!.icon;
    switch (icon.substring(0, 2)) {
      case '01':
        return const Color(0xFF4f46e5);
      case '02':
        return const Color(0xFF4338ca);
      case '03':
      case '04':
        return const Color(0xFF374151);
      case '09':
      case '10':
        return const Color(0xFF1e3a8a);
      case '11':
        return const Color(0xFF4338ca);
      case '13':
        return const Color(0xFF3b82f6);
      case '50':
        return const Color(0xFF374151);
      default:
        return const Color(0xFF0B0F19);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final weather = provider.weather;
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Text(
              '${provider.cityName ?? 'اختر مدينة'} ${provider.country ?? ''}'.trim(),
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.my_location, color: Colors.white),
                onPressed: provider.useCurrentLocation,
                tooltip: 'تحديد الموقع الحالي',
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () => Navigator.pushNamed(context, '/settings'),
                tooltip: 'الإعدادات',
              ),
            ],
          ),
          body: Stack(
            children: [
              AnimatedBuilder(
                animation: _bgController,
                builder: (context, child) {
                  return Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          _backgroundStart(provider),
                          _backgroundEnd(provider),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    color: Colors.black.withOpacity(0.25),
                  ),
                ),
              ),
              SafeArea(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : provider.error != null
                        ? _ErrorState(
                            message: provider.error!,
                            onRetry: provider.refreshWeather,
                          )
                        : _Content(
                            provider: provider,
                            weather: weather!,
                            bgController: _bgController,
                          ),
              ),
            ],
          ),
          floatingActionColumn: true,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: provider.refreshWeather,
            icon: const Icon(Icons.refresh),
            label: const Text('تحديث'),
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: 0,
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.black.withOpacity(0.35),
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: 'بحث عن مدينة',
              ),
              BottomNavigationBarItem(icon: Icon(Icons.lock), label: 'شاشة القفل'),
            ],
            onTap: (index) {
              if (index == 1) {
                Navigator.pushNamed(context, '/search');
              } else if (index == 2) {
                Navigator.pushNamed(context, '/lock');
              }
            },
          ),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  final AppProvider provider;
  final WeatherModel weather;
  final AnimationController bgController;

  const _Content({
    required this.provider,
    required this.weather,
    required this.bgController,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      child: Column(
        children: [
          // الساعة
          SizedBox(
            height: 250,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnalogClock(time: provider._now, size: 210)
                      .animate()
                      .fadeIn(duration: 700.ms)
                      .scale(delay: 200.ms),
                  const SizedBox(height: 16),
                  Text(
                    provider.formattedTime,
                    style: GoogleFonts.cairo(
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 1,
                      shadows: [
                        Shadow(
                          blurRadius: 20,
                          color: Colors.indigo.withOpacity(0.5),
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 700.ms).scale(delay: 400.ms),
                  const SizedBox(height: 8),
                  Text(
                    provider.formattedDay,
                    style: GoogleFonts.cairo(
                      fontSize: 22,
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    provider.formattedDate,
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // بطاقة الطقس الرئيسية
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              weather.temperature.toStringAsFixed(1),
                              style: GoogleFonts.cairo(
                                fontSize: 56,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'تشعر وكأنها ${weather.feelsLike.toStringAsFixed(1)}°',
                              style: GoogleFonts.cairo(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Icon(
                            weatherIcon(weather.icon),
                            size: 64,
                            color: weather.icon.endsWith('n')
                                ? Colors.white70
                                : Colors.amberAccent,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            weather.conditionAr.isNotEmpty
                                ? weather.conditionAr
                                : weather.condition,
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          if (weather.isDemo)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.amber.withOpacity(0.5)),
                              ),
                              child: const Text(
                                'تجريبي',
                                style: TextStyle(
                                  color: Colors.amber,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0),

          const SizedBox(height: 20),

          // تفاصيل سريعة
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatItem(
                    icon: Icons.thermostat,
                    label: 'مثل الشعور',
                    value: '${weather.feelsLike.toStringAsFixed(1)}°',
                  ),
                  _StatItem(
                    icon: Icons.water_drop,
                    label: 'الرطوبة',
                    value: '${weather.humidity}%',
                  ),
                  _StatItem(
                    icon: Icons.air,
                    label: 'الرياح',
                    value: '${weather.windSpeed.toStringAsFixed(1)} م/ث',
                  ),
                  _StatItem(
                    icon: Icons.accessibility,
                    label: 'الضغط',
                    value: '${weather.pressure.toStringAsFixed(0)} هكتوباسكال',
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.3, end: 0),

          const SizedBox(height: 20),

          // شروق وغروب
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _TimeStatItem(
                    icon: Icons.wb_sunny,
                    label: 'الشروق',
                    value: _formatUnix(weather.sunrise),
                  ),
                  _TimeStatItem(
                    icon: Icons.wb_twilight,
                    label: 'الغروب',
                    value: _formatUnix(weather.sunset),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.3, end: 0),

          const SizedBox(height: 20),

          // التوقعات بالساعة
          SizedBox(
            height: 150,
            child: HourlyForecast(hourly: weather.hourly),
          ).animate().fadeIn(duration: 900.ms).slideY(begin: 0.3, end: 0),

          const SizedBox(height: 20),

          // التوقعات اليومية
          DailyForecast(daily: weather.daily).animate().fadeIn(duration: 1000.ms).slideY(begin: 0.3, end: 0),
        ],
      ),
    );
  }

  String _formatUnix(int unix) {
    return DateFormat.Hm('ar_SA').format(DateTime.fromMillisecondsSinceEpoch(unix * 1000));
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _TimeStatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _TimeStatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}