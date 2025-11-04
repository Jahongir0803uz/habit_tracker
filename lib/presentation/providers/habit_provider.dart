import 'package:flutter/material.dart';
import '../../data/datasources/habit_local_datasource.dart';
import '../../data/repositories/habit_repository_impl.dart';
import '../../domain/entities/habit.dart';
import '../../domain/usecases/add_habit.dart';
import '../../domain/usecases/get_habits.dart';
import '../../domain/usecases/mark_habit_done.dart';
import '../../domain/usecases/get_progress.dart';

class HabitProvider with ChangeNotifier {
  final HabitRepositoryImpl _repository = HabitRepositoryImpl(HabitLocalDataSource());
  List<Habit> _habits = [];
  Map<String, dynamic> _progress = {};

  List<Habit> get habits => _habits;
  Map<String, dynamic> get progress => _progress;

  Future<void> loadHabits() async {
    _habits = await GetHabits(_repository).call();
    notifyListeners();
  }

  Future<void> addNewHabit(String name) async {
    await AddHabit(_repository).call(name);
    await loadHabits();
  }

  Future<void> markDone(String habitId, DateTime date) async {
    await MarkHabitDone(_repository).call(habitId, date);
    await loadHabits();
  }

  Future<void> loadMonthlyProgress(String habitId, {DateTime? month}) async {
    final now = DateTime.now();
    final targetMonth = month ?? DateTime(now.year, now.month);
    _progress = await GetProgress(_repository).call(habitId, month: targetMonth);
    notifyListeners();
  }
}