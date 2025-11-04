import '../repositories/habit_repository.dart';

class AddHabit {
  final HabitRepository repository;

  AddHabit(this.repository);

  Future<void> call(String name) {
    return repository.addHabit(name);
  }
}