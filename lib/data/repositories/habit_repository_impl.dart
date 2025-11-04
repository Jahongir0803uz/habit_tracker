import 'dart:math';
import '../../domain/entities/habit.dart';
import '../../domain/repositories/habit_repository.dart';
import '../datasources/habit_local_datasource.dart';

class HabitRepositoryImpl implements HabitRepository {
  final HabitLocalDataSource localDataSource;

  HabitRepositoryImpl(this.localDataSource);

  @override
  Future<List<Habit>> getHabits() {
    return localDataSource.getHabits();
  }

  @override
  Future<void> addHabit(String name) async {
    final habits = await getHabits();
    final newHabit = Habit(
      id: Random().nextInt(100000).toString(),  // Simple ID generation
      name: name,
    );
    habits.add(newHabit);
    await localDataSource.saveHabits(habits);
  }

  @override
  Future<void> markHabitDone(String habitId, DateTime date) async {
    final habits = await getHabits();
    final habitIndex = habits.indexWhere((h) => h.id == habitId);
    if (habitIndex != -1) {
      final habit = habits[habitIndex];
      final updatedHabit = habit.copyWith(
        completionDates: {...habit.completionDates}..[date] = true,
      );
      habits[habitIndex] = updatedHabit;
      await localDataSource.saveHabits(habits);
    }
  }

  @override
  @override
  Future<Map<String, dynamic>> getProgress(
      String habitId,
      DateTime startDate,
      DateTime endDate,
      ) async {
    final habits = await getHabits();
    final habit = habits.firstWhere((h) => h.id == habitId, orElse: () => Habit(id: '', name: ''));

    if (habit.id.isEmpty) return {};

    final Map<DateTime, bool> monthlyData = {};
    for (var d = startDate; d.isBefore(endDate.add(const Duration(days: 1))); d = d.add(const Duration(days: 1))) {
      final normalizedDate = DateTime(d.year, d.month, d.day);
      monthlyData[normalizedDate] = habit.completionDates[normalizedDate] ?? false;
    }

    final completedDays = monthlyData.values.where((done) => done).length;
    final totalDays = monthlyData.length;
    final percentage = totalDays > 0 ? (completedDays / totalDays) * 100 : 0.0;

    int currentStreak = 0;
    var checkDate = endDate;
    while (checkDate.isAfter(startDate.subtract(const Duration(days: 1)))) {
      final normalized = DateTime(checkDate.year, checkDate.month, checkDate.day);
      if (monthlyData[normalized] == true) {
        currentStreak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (checkDate.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
        break;
      } else {
        break;
      }
    }

    return {
      'monthlyData': monthlyData, // {DateTime: bool}
      'completedDays': completedDays,
      'totalDays': totalDays,
      'percentage': percentage,
      'currentStreak': currentStreak,
    };
  }
}