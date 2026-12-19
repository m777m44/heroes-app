import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/di/injection_container.dart';
import '../../core/utils/haptic_util.dart';
import '../../domain/entities/weather_entity.dart';
import '../providers/weather_provider.dart';
import '../screens/lock_screen_preview.dart';
import '../widgets/animated_background.dart';
import '../widgets/custom_elevated_button.dart';
import '../widgets/glass_weather_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final WeatherProvider _weatherProvider;
  late final AnimationController _bgController;
  late final Timer _clockTimer;
  DateTime _now = DateTime.now();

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
    _weatherProvider = WeatherProvider(InjectionContainer.getWeatherUseCase);
    _weatherProvider.loadWeather(AppStrings.city);

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _bgController.dispose();
    _weatherProvider.dispose();
    super.dispose();
  }

  String _formatTime() => DateFormat.Hm('ar_SA').format(_now);
  String _formatDate() => DateFormat.yMMMMd('ar_SA').format(_now);
  String _formatDay() => DateFormat.EEEE('ar_SA').format(_now);

  void _openLockScreen() {
    HapticUtil.buttonTap();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LockScreenPreview(
          time: _formatTime(),
          date: _formatDate(),
          day: _formatDay(),
          weather: _weatherProvider.weather ??
              const WeatherEntity(
                city: 'الرياض',
                temperature: 28.5,
                condition: 'مشمس',
                iconCode: '01d',
                isMock: true,
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        controller: _bgController,
        colors: _bgColors,
        child: SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              children: [
                const SizedBox(height: 40),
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
                            color: AppColors.textPrimary,
                            letterSpacing: 2,
                            shadows: [
                              Shadow(
                                blurRadius: 24,
                                color: AppColors.primary.withOpacity(0.6),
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
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _formatDate(),
                          style: GoogleFonts.cairo(
                            fontSize: 18,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: ListenableBuilder(
                      listenable: _weatherProvider,
                      builder: (context, _) {
                        if (_weatherProvider.isLoading) {
                          return const CircularProgressIndicator(
                            color: AppColors.primary,
                          );
                        }
                        if (_weatherProvider.error != null) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.error_outline,
                                  color: AppColors.textTertiary, size: 48),
                              const SizedBox(height: 12),
                              Text(
                                _weatherProvider.error!,
                                style: GoogleFonts.cairo(
                                  color: AppColors.textTertiary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          );
                        }
                        return GlassWeatherCard(
                          weather: _weatherProvider.weather ??
                              const WeatherEntity(
                                city: 'الرياض',
                                temperature: 28.5,
                                condition: 'مشمس',
                                iconCode: '01d',
                                isMock: true,
                              ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: CustomElevatedButton(
                    onPressed: _openLockScreen,
                    icon: const Icon(Icons.lock, color: Colors.white),
                    label: AppStrings.lockScreen,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}