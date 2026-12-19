import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _apiController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final key = context.read<AppProvider>().apiKey;
    if (key != null) _apiController.text = key;
  }

  @override
  void dispose() {
    _apiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('الإعدادات'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: ListView(
              children: [
                const SizedBox(height: 16),
                GlassCard(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.dark_mode, color: Colors.white70),
                        title: Text(
                          'الوضع الليلي',
                          style: GoogleFonts.cairo(color: Colors.white),
                        ),
                        subtitle: Text(
                          provider.themeMode == ThemeMode.dark
                              + const Text('مفعل')
                              ? 'مفعل'
                              : 'غير مفعل',
                          style: const TextStyle(color: Colors.white54),
                        ),
                        trailing: Switch(
                          value: provider.themeMode == ThemeMode.dark,
                          onChanged: (_) => provider.setThemeMode(
                            provider.themeMode == ThemeMode.dark
                                ? ThemeMode.light
                                : ThemeMode.dark,
                          ),
                        ),
                      ),
                      const Divider(height: 1, color: Colors.white12),
                      ListTile(
                        leading: const Icon(Icons.language, color: Colors.white70),
                        title: Text(
                          'اللغة',
                          style: GoogleFonts.cairo(color: Colors.white),
                        ),
                        subtitle: Text(
                          provider.locale.languageCode == 'ar' ? 'العربية' : 'English',
                          style: const TextStyle(color: Colors.white54),
                        ),
                        trailing: DropdownButton<String>(
                          value: provider.locale.languageCode,
                          dropdownColor: const Color(0xFF1F2937),
                          style: const TextStyle(color: Colors.white),
                          items: const [
                            DropdownMenuItem(value: 'ar', child: Text('العربية')),
                            DropdownMenuItem(value: 'en', child: Text('English')),
                          ],
                          onChanged: (val) {
                            if (val == null) return;
                            provider.setLanguage(Locale(val, val == 'ar' ? 'SA' : 'US'));
                          },
                        ),
                      ),
                      const Divider(height: 1, color: Colors.white12),
                      ListTile(
                        leading: const Icon(Icons.access_time, color: Colors.white70),
                        title: Text(
                          'تنسيق الوقت 24 ساعة',
                          style: GoogleFonts.cairo(color: Colors.white),
                        ),
                        trailing: Switch(
                          value: provider.timeFormat24,
                          onChanged: provider.setTimeFormat24,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GlassCard(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مفتاح OpenWeatherMap API',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _apiController,
                          obscureText: true,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'أدخل المفتاح هنا',
                            hintStyle: const TextStyle(color: Colors.white54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.white24),
                            ),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.check, color: Colors.white70),
                              onPressed: () async {
                                await provider.setApiKey(
                                  _apiController.text.trim().isEmpty
                                      ? null
                                      : _apiController.text.trim(),
                                );
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم حفظ المفتاح'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          provider.isDemo
                              ? 'ملاحظة: يتم عرض بيانات تجريبية لأن المفتاح غير مضبط.'
                              : 'تم تفعيل API الفعال.',
                          style: GoogleFonts.cairo(
                            color: provider.isDemo ? Colors.amber : Colors.green,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                GlassCard(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListTile(
                    leading: const Icon(Icons.info, color: Colors.white70),
                    title: Text(
                      'عن التطبيق',
                      style: GoogleFonts.cairo(color: Colors.white),
                    ),
                    subtitle: const Text(
                      'الوقت والطقس الاحترافي\nالإصدار 2.0.0',
                      style: TextStyle(color: Colors.white54),
                    ),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'الوقت والطقس',
                        applicationVersion: '2.0.0',
                        applicationIcon: const Icon(Icons.access_time, color: Colors.indigoAccent),
                        children: [
                          Text(
                            'يعتمد على بيانات حقيقية من OpenWeatherMap.\nاختر أي مدينة في العالم لعرض الطقس واللحظة الزمنية بدقة.',
                            style: GoogleFonts.cairo(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }
}