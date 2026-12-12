import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/task_provider.dart';
import '../widgets/add_edit_task_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/task_card.dart';
import 'settings_screen.dart';
import 'task_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _statItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.w900, color: color),
        ),
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.filteredTasks;
    final hasQuery = provider.query.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مهامي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'الإعدادات',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddEditTaskSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('مهمة جديدة'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setQuery,
              decoration: const InputDecoration(
                hintText: 'ابحث عن مهمة...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                        child: _statItem(
                            'الكل', provider.totalCount, AppColors.primary)),
                    Expanded(
                        child: _statItem('قادمة', provider.upcomingCount,
                            AppColors.secondary)),
                    Expanded(
                        child: _statItem(
                            'منجزة', provider.doneCount, AppColors.success)),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: provider.filter == TaskFilter.all,
                  onSelected: (_) => provider.setFilter(TaskFilter.all),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('القادمة'),
                  selected: provider.filter == TaskFilter.upcoming,
                  onSelected: (_) => provider.setFilter(TaskFilter.upcoming),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('المنجزة'),
                  selected: provider.filter == TaskFilter.done,
                  onSelected: (_) => provider.setFilter(TaskFilter.done),
                ),
              ],
            ),
          ),
          if (tasks.isEmpty)
            Expanded(
              child: EmptyState(
                onAdd: () => showAddEditTaskSheet(context),
                title: hasQuery ? 'لا توجد نتائج' : 'لا توجد مهام بعد',
                message: hasQuery
                    ? 'جرّب كلمة بحث أخرى أو أضف مهمة جديدة'
                    : 'اضغط على زر + لإضافة أول مهمة وتنظيم يومك',
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: tasks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return TaskCard(
                    task: task,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => TaskDetailScreen(task: task)),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}