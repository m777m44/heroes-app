import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

// ===================== الموديل =====================
class WeatherInfo {
  final String city;
  final double temperature;
  final String condition;
  final String iconCode;

  WeatherInfo({
    required this.city,
    required this.temperature,
    required this.condition,
    required this.iconCode,
  });

  factory WeatherInfo.mock() => const WeatherInfo(
        city: 'الرياض',
        temperature: 28.5,
        condition: 'مشمس',
        iconCode: '01d',
      );
}

// ===================== خدمة الطقس =====================
class WeatherService {
  // استبدل بمفتاح API حقيقي من OpenWeatherMap عند التوفر
  static const String _apiKey = 'YOUR_OPENWEATHER_API_KEY';
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  static Future<WeatherInfo> fetchWeather({required String city}) async {
    if (_apiKey == 'YOUR_OPENWEATHER_API_KEY') {
      // محاكاة عند عدم وجود مفتاح API حقيقي
      await Future.delayed(const Duration(seconds: 1));
      return WeatherInfo.mock();
    }

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?q=$city&appid=$_apiKey&units=metric&lang=ar'),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return WeatherInfo(
          city: data['name'] ?? city,
          temperature: (data['main']['temp'] as num).toDouble(),
          condition: data['weather'][0]['description'] ?? 'غير محدد',
          iconCode: data['weather'][0]['icon'] ?? '01d',
        );
      } else {
        return WeatherInfo.mock();
      }
    } catch (_) {
      return WeatherInfo.mock();
    }
  }
}

// ===================== نقطة الدخول =====================
void main() {
  runApp(const HeroClockWeatherApp());
}

class HeroClockWeatherApp extends StatelessWidget {
  const HeroClockWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'الوقت والطقس',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [Locale('ar', 'SA'), Locale('en', 'US')],
      localizationsDelegates: const [],
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.cairo().fontFamily,
        brightness: Brightness.dark,
      ),
      home: const HomeScreen(),
    );
  }
}

// ===================== الشاشة الرئيسية =====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgController;
  late Timer _clockTimer;
  DateTime _now = DateTime.now();
  WeatherInfo _weather = WeatherInfo.mock();
  bool _isLoading = true;

  // تدرجات ألوان للخلفية المتحركة
  static const List<Color> _bgColors = [
    Color(0xFF0f172a),
    Color(0xFF1e293b),
    Color(0xFF334155),
    Color(0xFF1e293b),
    Color(0xFF0f172a),
  ];

  @override
  void initState() {
    super.initState();

    // controlled backgroud animation
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    // تحديث الوقت كل ثانية
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });

    _loadWeather();
  }

  Future<void> _loadWeather() async {
    setState(() => _isLoading = true);
    final weather = await WeatherService.fetchWeather(city: 'الرياض');
    if (mounted) {
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _bgController.dispose();
    super.dispose();
  }

  String _formatTime() {
    return DateFormat.Hm('ar_SA').format(_now);
  }

  String _formatDate() {
    return DateFormat.yMMMMd('ar_SA').format(_now);
  }

  String _formatDay() {
    return DateFormat.EEEE('ar_SA').format(_now);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _bgColors,
          ),
        ),
        child: SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (context, child) {
                // تأثير تحريك خفيف على البطاقة الخلفية عبر التحوير
                return Transform.translate(
                  offset: Offset(0, 10 * _bgController.value.sin()),
                  child: child,
                );
              },
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // بطاقة الوقت والتاريخ
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _formatTime(),
                            style: GoogleFonts.cairo(
                              fontSize: 72,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 2,
                              shadows: [
                                Shadow(
                                  blurRadius: 24,
                                  color: Colors.indigo.withOpacity(0.6),
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: 600.ms).scale(),
                          const SizedBox(height: 12),
                          Text(
                            _formatDay(),
                            style: GoogleFonts.cairo(
                              fontSize: 24,
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _formatDate(),
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              color: Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // بطاقة الطقس
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: _isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.indigoAccent,
                            )
                          : GlassWeatherCard(weather: _weather),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // زر شاشة القفل
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => LockScreenPreview(
                                time: _formatTime(),
                                date: _formatDate(),
                                day: _formatDay(),
                                weather: _weather,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.lock, color: Colors.white),
                        label: const Text(
                          'تفعيل شاشة القفل',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo.withOpacity(0.55),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 12,
                          shadowColor: Colors.indigo.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===================== بطاقة الطقس الزجاجية =====================
class GlassWeatherCard extends StatelessWidget {
  final WeatherInfo weather;
  const GlassWeatherCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: Colors.white.withOpacity(0.1),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _weatherIcon(weather.iconCode),
              size: 72,
              color: Colors.amberAccent,
            ),
            const SizedBox(height: 12),
            Text(
              weather.city,
              style: GoogleFonts.cairo(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${weather.temperature.toStringAsFixed(1)}°C',
              style: GoogleFonts.cairo(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weather.condition,
              style: GoogleFonts.cairo(
                fontSize: 18,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.3, end: 0);
  }

  IconData _weatherIcon(String code) {
    switch (code) {
      case '01d':
      case '01n':
        return Icons.wb_sunny;
      case '02d':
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
        return Icons.beach_access;
      case '11d':
      case '11n':
        return Icons.thunderstorm;
      case '13d':
      case '13n':
        return Icons.ac_unit;
      case '50d':
      case '50n':
        return Icons.water_drop;
      default:
        return Icons.wb_sunny;
    }
  }
}

// ===================== شاشة القفل الداخلية =====================
class LockScreenPreview extends StatelessWidget {
  final String time;
  final String date;
  final String day;
  final WeatherInfo weather;

  const LockScreenPreview({
    super.key,
    required this.time,
    required this.date,
    required this.day,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              const Color(0xFF1e1b4b),
              const Color(0xFF020617),
            ],
          ),
        ),
        child: SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, size: 64, color: Colors.white38),
                const SizedBox(height: 32),
                Text(
                  time,
                  style: GoogleFonts.cairo(
                    fontSize: 80,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  day,
                  style: GoogleFonts.cairo(
                    fontSize: 24,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  date,
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _weatherIcon(weather.iconCode),
                        color: Colors.amberAccent,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            weather.city,
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${weather.temperature.toStringAsFixed(1)}°C • ${weather.condition}',
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'العودة للشاشة الرئيسية',
                    style: TextStyle(
                      color: Colors.indigoAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _weatherIcon(String code) {
    switch (code) {
      case '01d':
      case '01n':
        return Icons.wb_sunny;
      case '02d':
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
        return Icons.beach_access;
      case '11d':
      case '11n':
        return Icons.thunderstorm;
      case '13d':
      case '13n':
        return Icons.ac_unit;
      case '50d':
      case '50n':
        return Icons.water_drop;
      default:
        return Icons.wb_sunny;
    }
  }
}