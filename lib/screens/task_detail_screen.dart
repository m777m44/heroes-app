import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/add_edit_task_sheet.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.task});

  final Task task;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  void _refresh() {
    final updated = context.read<TaskProvider>().getById(_task.id);
    if (updated != null && mounted) setState(() => _task = updated);
  }

  Future<void> _toggle() async {
    await context.read<TaskProvider>().toggleTask(_task.id);
    _refresh();
  }

  Future<void> _edit() async {
    await showAddEditTaskSheet(context, task: _task);
    _refresh();
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('حذف المهمة؟'),
            content: Text('سيتم حذف «${_task.title}» نهائيًا.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.red.shade600),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('حذف'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;
    await context.read<TaskProvider>().deleteTask(_task.id);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المهمة'),
        actions: [
          IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'تعديل',
              onPressed: _edit),
          IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'حذف',
              onPressed: _delete),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Chip(
                      avatar: Icon(
                        _task.isDone ? Icons.check : Icons.schedule,
                        size: 16,
                        color: _task.isDone
                            ? AppColors.success
                            : AppColors.primary,
                      ),
                      label: Text(_task.isDone ? 'منجزة' : 'قادمة'),
                      backgroundColor: (_task.isDone
                              ? AppColors.success
                              : AppColors.primary)
                          .withOpacity(0.12),
                      side: BorderSide.none,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _task.title,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        decoration:
                            _task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (_task.description.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(_task.description,
                          style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[700],
                              height: 1.6)),
                    ],
                    const Divider(height: 32),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_month_outlined),
                      title: Text(
                        DateFormat('EEEE، d MMMM yyyy', 'ar')
                            .format(_task.dueDate),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text('تاريخ الاستحقاق'),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.create_outlined),
                      title: Text(
                        DateFormat('d MMMM yyyy - hh:mm a', 'ar')
                            .format(_task.createdAt),
                      ),
                      subtitle: const Text('تاريخ الإنشاء'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _toggle,
              icon: Icon(_task.isDone ? Icons.undo : Icons.check),
              label: Text(_task.isDone ? 'إلغاء الإنجاز' : 'تعليمه كمنجز'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _edit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('تعديل المهمة'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('حذف'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: Colors.red.shade600,
                      side: BorderSide(color: Colors.red.shade300),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}