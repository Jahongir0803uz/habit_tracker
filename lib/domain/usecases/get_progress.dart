import '../repositories/habit_repository.dart';

class GetProgress {
  final HabitRepository repository;

  GetProgress(this.repository);

  Future<Map<String, dynamic>> call(String habitId, {DateTime? month}) async {
    final now = DateTime.now();
    final targetMonth = month ?? DateTime(now.year, now.month);
    final startOfMonth = DateTime(targetMonth.year, targetMonth.month, 1);
    final endOfMonth = DateTime(targetMonth.year, targetMonth.month + 1, 0);

    return repository.getProgress(habitId, startOfMonth, endOfMonth);
  }
}