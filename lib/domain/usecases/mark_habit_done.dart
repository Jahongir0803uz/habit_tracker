import '../repositories/habit_repository.dart';

class MarkHabitDone {
  final HabitRepository repository;

  MarkHabitDone(this.repository);

  Future<void> call(String habitId, DateTime date) {
    return repository.markHabitDone(habitId, date);
  }
}