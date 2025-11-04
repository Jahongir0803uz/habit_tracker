import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/habit.dart';

class HabitLocalDataSource {
  static const String habitsKey = 'habits';

  Future<List<Habit>> getHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(habitsKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Habit.fromJson(json)).toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(habits.map((habit) => habit.toJson()).toList());
    await prefs.setString(habitsKey, jsonString);
  }
}