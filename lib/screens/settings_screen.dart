import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: destructive ? Colors.red.shade600 : null,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      ) ??
      false;
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('الوضع الليلي'),
            subtitle: const Text('تبديل المظهر بين الفاتح والداكن'),
            value: themeProvider.isDark,
            onChanged: themeProvider.setDarkMode,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.bar_chart_outlined),
            title: Text(
                'كل المهام: ${taskProvider.totalCount}   •   منجزة: ${taskProvider.doneCount}   •   قادمة: ${taskProvider.upcomingCount}'),
            subtitle: const Text('إحصائيات مهامك'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('مسح المهام المنجزة'),
            subtitle: const Text('حذف كل المهام المعلّمة كمنجزة'),
            enabled: taskProvider.doneCount > 0,
            onTap: () async {
              final ok = await _confirm(
                context,
                title: 'مسح المنجزة؟',
                message: 'سيتم حذف كل المهام المنجزة نهائيًا.',
                confirmLabel: 'مسح',
                destructive: true,
              );
              if (ok) await taskProvider.clearCompleted();
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
            title: const Text('حذف كل المهام',
                style: TextStyle(color: Colors.red)),
            enabled: taskProvider.totalCount > 0,
            onTap: () async {
              final ok = await _confirm(
                context,
                title: 'حذف كل شيء؟',
                message: 'سيتم حذف جميع المهام نهائيًا ولا يمكن التراجع.',
                confirmLabel: 'حذف الكل',
                destructive: true,
              );
              if (ok) await taskProvider.deleteAll();
            },
          ),
          const Divider(),
          const AboutListTile(
            icon: Icon(Icons.check_circle_outline),
            applicationName: 'مهامي',
            applicationVersion: '1.0.0',
            applicationLegalese:
                'تطبيق مهام عربي يعمل بالكامل بدون إنترنت مع حفظ محلي آمن.',
            aboutBoxChildren: [
              SizedBox(height: 8),
              Text('الإصدار 1.0.0 — نظّم يومك ببساطة.'),
            ],
          ),
        ],
      ),
    );
  }
}