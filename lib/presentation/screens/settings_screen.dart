import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../presentation/providers/settings_provider.dart';
import '../../core/utils/haptic_util.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          title: Text(AppStrings.settings, style: TextStyle(fontWeight: FontWeight.w700)),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              children: [
                // Theme Section
                _SectionHeader(title: 'المظهر', icon: Icons.palette_outlined),
                const SizedBox(height: 12),
                _ThemeSelector(settings: settings, isDark: isDark),
                const SizedBox(height: 24),

                // Accent Color
                _SectionHeader(title: 'اللون المميز', icon: Icons.color_lens_outlined),
                const SizedBox(height: 12),
                _AccentColorPicker(settings: settings),
                const SizedBox(height: 24),

                // Language
                _SectionHeader(title: 'اللغة', icon: Icons.language_outlined),
                const SizedBox(height: 12),
                _LanguageSelector(settings: settings),
                const SizedBox(height: 24),

                // Units
                _SectionHeader(title: 'الوحدات', icon: Icons.straighten_outlined),
                const SizedBox(height: 12),
                _UnitsToggle(settings: settings),
                const SizedBox(height: 24),

                // General Toggles
                _SectionHeader(title: 'عام', icon: Icons.tune_outlined),
                const SizedBox(height: 12),
                _GeneralToggles(settings: settings),
                const SizedBox(height: 24),

                // Lock Screen
                _SectionHeader(title: 'شاشة القفل', icon: Icons.lock_outlined),
                const SizedBox(height: 12),
                _LockScreenSettings(settings: settings),
                const SizedBox(height: 24),

                // About
                _SectionHeader(title: 'حول', icon: Icons.info_outline),
                const SizedBox(height: 12),
                _AboutSection(isDark: isDark),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
        const SizedBox(width: 10),
        Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
      ],
    ).animate().fadeIn().slideX(begin: -0.1);
  }
}

class _ThemeSelector extends StatelessWidget {
  final SettingsProvider settings;
  final bool isDark;
  const _ThemeSelector({required this.settings, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: _ThemeOption(title: 'فاتح', icon: Icons.light_mode_rounded, value: ThemeMode.light, current: settings.themeMode, onTap: () => settings.setThemeMode(ThemeMode.light))),
        const SizedBox(width: 12),
        Expanded(child: _ThemeOption(title: 'داكن', icon: Icons.dark_mode_rounded, value: ThemeMode.dark, current: settings.themeMode, onTap: () => settings.setThemeMode(ThemeMode.dark))),
        const SizedBox(width: 12),
        Expanded(child: _ThemeOption(title: 'النظام', icon: Icons.settings_system_daydream_rounded, value: ThemeMode.system, current: settings.themeMode, onTap: () => settings.setThemeMode(ThemeMode.system))),
      ],
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final ThemeMode value;
  final ThemeMode current;
  final VoidCallback onTap;
  const _ThemeOption({required this.title, required this.icon, required this.value, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final selected = current == value;
    final theme = Theme.of(context);
    return InkWell(
      onTap: () { HapticUtil.selection(); onTap(); },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: selected ? LinearGradient(colors: [theme.colorScheme.primary, theme.colorScheme.primary.withValues(alpha: 0.8)]) : null,
          color: selected ? null : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
          border: Border.all(color: selected ? theme.colorScheme.primary : theme.dividerColor.withValues(alpha: 0.3), width: selected ? 2 : 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? Colors.white : theme.colorScheme.onSurface, size: 28),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: selected ? Colors.white : theme.colorScheme.onSurface, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    ).animate().scale(duration: 200.ms);
  }
}

class _AccentColorPicker extends StatelessWidget {
  final SettingsProvider settings;
  const _AccentColorPicker({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12, runSpacing: 12,
      children: AppColors.accentColors.entries.map((entry) {
        final selected = settings.accentColorKey == entry.key;
        return InkWell(
          onTap: () { HapticUtil.selection(); settings.setAccentColor(entry.key); },
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 56, height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(colors: [entry.value, entry.value.withValues(alpha: 0.7)]),
              border: Border.all(color: selected ? Colors.white : Colors.transparent, width: 3),
              boxShadow: [
                BoxShadow(color: entry.value.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4)),
              ],
            ),
            child: selected ? const Icon(Icons.check_rounded, color: Colors.white, size: 28) : null,
          ),
        ).animate().scale(duration: 200.ms, delay: Duration(milliseconds: 30 * AppColors.accentColors.keys.toList().indexOf(entry.key)));
      }).toList(),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  final SettingsProvider settings;
  const _LanguageSelector({required this.settings});

  @override
  Widget build(BuildContext context) {
    final locales = [
      const Locale('ar', 'AE'),
      const Locale('en', 'US'),
    ];
    return Row(
      children: locales.map((locale) {
        final selected = settings.locale == locale;
        return Expanded(
          child: InkWell(
            onTap: () { HapticUtil.selection(); settings.setLocale(locale); },
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: selected ? LinearGradient(colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary.withValues(alpha: 0.8)]) : null,
                color: selected ? null : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
                border: Border.all(color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                locale.languageCode == 'ar' ? 'العربية' : 'English',
                textAlign: TextAlign.center,
                style: TextStyle(color: selected ? Colors.white : Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _UnitsToggle extends StatelessWidget {
  final SettingsProvider settings;
  const _UnitsToggle({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _UnitOption(title: 'مترية (°C، م/ث، كم)', value: true, current: settings.useMetric, onTap: () { HapticUtil.selection(); settings.setUseMetric(true); })),
        const SizedBox(width: 12),
        Expanded(child: _UnitOption(title: 'إمبراطورية (°F، ميل/س، ميل)', value: false, current: settings.useMetric, onTap: () { HapticUtil.selection(); settings.setUseMetric(false); })),
      ],
    );
  }
}

class _UnitOption extends StatelessWidget {
  final String title;
  final bool value;
  final bool current;
  final VoidCallback onTap;
  const _UnitOption({required this.title, required this.value, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final selected = current == value;
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: selected ? LinearGradient(colors: [theme.colorScheme.primary, theme.colorScheme.primary.withValues(alpha: 0.8)]) : null,
          color: selected ? null : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
          border: Border.all(color: selected ? theme.colorScheme.primary : theme.dividerColor.withValues(alpha: 0.3)),
        ),
        child: Text(title, textAlign: TextAlign.center, style: TextStyle(color: selected ? Colors.white : theme.colorScheme.onSurface, fontWeight: FontWeight.w500)),
      ),
    );
  }
}

class _GeneralToggles extends StatelessWidget {
  final SettingsProvider settings;
  const _GeneralToggles({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ToggleTile(title: 'بيانات تجريبية', subtitle: 'استخدام بيانات وهمية للاختبار', value: settings.useMockData, onChanged: (v) { HapticUtil.selection(); settings.setUseMockData(v); }),
        _ToggleTile(title: 'الأصوات', subtitle: 'نقرات ولغة صوتية', value: settings.soundEnabled, onChanged: (v) { HapticUtil.selection(); settings.setSoundEnabled(v); }),
        _ToggleTile(title: 'الرسوم المتحركة', subtitle: 'تأثيرات بصرية متقدمة', value: settings.animationsEnabled, onChanged: (v) { HapticUtil.selection(); settings.setAnimationsEnabled(v); }),
      ],
    );
  }
}

class _LockScreenSettings extends StatelessWidget {
  final SettingsProvider settings;
  const _LockScreenSettings({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ToggleTile(title: 'تفعيل شاشة القفل', subtitle: 'عرض الوقت والطقس على شاشة القفل', value: settings.lockScreenEnabled, onChanged: (v) { HapticUtil.selection(); settings.setLockScreenEnabled(v); }),
        ListTile(
          leading: Icon(Icons.preview_rounded, color: Theme.of(context).colorScheme.primary),
          title: Text('معاينة شاشة القفل', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('عرض تجريبي لشاشة القفل', style: Theme.of(context).textTheme.bodySmall),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.pushNamed(context, '/lock-preview'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        ),
      ],
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile({required this.title, required this.subtitle, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: SwitchListTile(
        title: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        value: value,
        onChanged: onChanged,
        activeColor: theme.colorScheme.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  final bool isDark;
  const _AboutSection({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary.withValues(alpha: 0.1), theme.colorScheme.secondary.withValues(alpha: 0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(Icons.widgets_rounded, size: 48, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text('Hero Clock Weather', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('v1.0.0', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6))),
          const SizedBox(height: 16),
          Text('تطبيق احترافي للساعة والطقس بتصميم Glassmorphism ثلاثي الأبعاد، يدعم شاشة القفل، الثيمات المتعددة، واللغة العربية.',
            style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.code_rounded, size: 18),
                label: const Text('الكود المصدري'),
                onPressed: () => launchUrl(Uri.parse('https://github.com')),
              ),
              const SizedBox(width: 12),
              TextButton.icon(
                icon: const Icon(Icons.bug_report_rounded, size: 18),
                label: const Text('الإبلاغ عن خطأ'),
                onPressed: () => launchUrl(Uri.parse('https://github.com/issues')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
