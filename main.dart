import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:hero_clock_weather/core/constants/app_colors.dart';
import 'package:hero_clock_weather/core/constants/app_strings.dart';
import 'package:hero_clock_weather/core/di/injection_container.dart' as di;
import 'package:hero_clock_weather/core/theme/app_theme.dart';
import 'package:hero_clock_weather/presentation/providers/settings_provider.dart';
import 'package:hero_clock_weather/presentation/providers/weather_provider.dart';
import 'package:hero_clock_weather/presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const HeroClockWeatherApp());
}

class HeroClockWeatherApp extends StatelessWidget {
  const HeroClockWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<WeatherProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<SettingsProvider>()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          final accent = AppColors.accentColors[settings.accentColorKey] ??
              AppColors.accentColors['blue']!;

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppStrings.appName,
            locale: settings.locale,
            supportedLocales: const [
              Locale('ar', 'AE'),
              Locale('en', 'US'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.lightTheme(accent),
            darkTheme: AppTheme.darkTheme(accent),
            themeMode: settings.themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}