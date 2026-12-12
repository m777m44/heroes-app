import 'package:flutter_test/flutter_test.dart';
import 'package:mahami/models/task.dart';

void main() {
  test('Task copyWith يحفظ البيانات ويغيّر الحالة فقط', () {
    final task = Task(
      id: '1',
      title: 'مهمة اختبار',
      dueDate: DateTime(2025, 1, 1),
      createdAt: DateTime(2025, 1, 1),
    );
    final updated = task.copyWith(isDone: true);
    expect(updated.isDone, isTrue);
    expect(updated.title, task.title);
    expect(updated.id, task.id);
  });
}