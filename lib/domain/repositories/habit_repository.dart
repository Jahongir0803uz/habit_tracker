import '../entities/habit.dart';

abstract class HabitRepository {
  Future<List<Habit>> getHabits();
  Future<void> addHabit(String name);
  Future<void> markHabitDone(String habitId, DateTime date);
  Future<Map<String, dynamic>> getProgress(
      String habitId,
      DateTime startDate,
      DateTime endDate,
      );
}