import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/habit.dart';
import '../providers/habit_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _habitController = TextEditingController();
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HabitProvider>(context, listen: false).loadHabits();
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final habitProvider = Provider.of<HabitProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.primaryColor.withOpacity(0.1), Colors.white],
          ),
        ),
        child: Column(
          children: [
            // Add Habit
            _buildAddHabitCard(theme),
            const SizedBox(height: 16),
            // Habits List
            Expanded(
              child: habitProvider.habits.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: habitProvider.habits.length,
                itemBuilder: (context, index) {
                  final habit = habitProvider.habits[index];
                  return _buildHabitCard(habit, habitProvider, theme);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddHabitCard(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _habitController,
                  decoration: InputDecoration(
                    labelText: 'Yangi odat qo\'shish',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    prefixIcon: const Icon(Icons.lightbulb_outline, color: Colors.orange),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () {
                  if (_habitController.text.trim().isNotEmpty) {
                    Provider.of<HabitProvider>(context, listen: false)
                        .addNewHabit(_habitController.text.trim());
                    _habitController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Odat muvaffaqiyatli qo\'shildi!'), backgroundColor: Colors.green),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.orange,
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 28),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome, size: 100, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Hali hech qanday odat yo\'q.\nYangi odatni boshlang!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitCard(Habit habit, HabitProvider provider, ThemeData theme) {
    final today = DateTime.now();
    final isDoneToday = habit.completionDates[today] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showMonthlyProgressDialog(context, habit, provider),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: isDoneToday ? Colors.green : Colors.blue,
                child: Icon(
                  isDoneToday ? Icons.check : Icons.schedule,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        decoration: isDoneToday ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      isDoneToday ? 'Bugun bajarildi' : 'Bugun kutilmoqda',
                      style: TextStyle(
                        color: isDoneToday ? Colors.green[700] : Colors.orange[700],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.check_circle, color: isDoneToday ? Colors.green : Colors.grey),
                onPressed: isDoneToday
                    ? null
                    : () {
                  provider.markDone(habit.id, today);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${habit.name} – bugun bajarildi!'), backgroundColor: Colors.green),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMonthlyProgressDialog(BuildContext context, Habit habit, HabitProvider provider) async {
    await provider.loadMonthlyProgress(habit.id);
    if (!mounted) return;

    final progress = provider.progress;
    final monthlyData = progress['monthlyData'] as Map<DateTime, bool>? ?? {};
    final percentage = progress['percentage']?.toDouble() ?? 0.0;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${habit.name} – Oylik Progress',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              // 30 kunlik grid
              _buildCalendarGrid(monthlyData, provider, habit.id),
              const SizedBox(height: 20),
              // Statistika
              _buildStatsRow(progress),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Yopish'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarGrid(Map<DateTime, bool> data, HabitProvider provider, String habitId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0);

    List<Widget> days = [];
    for (var d = start; d.isBefore(end.add(const Duration(days: 1))); d = d.add(const Duration(days: 1))) {
      final date = DateTime(d.year, d.month, d.day);
      final isDone = data[date] ?? false;
      final isToday = date == today;
      final isFuture = date.isAfter(today);

      days.add(
        GestureDetector(
          onTap: isFuture
              ? null
              : () {
            provider.markDone(habitId, date);
            Navigator.pop(context);
            _showMonthlyProgressDialog(context, provider.habits.firstWhere((h) => h.id == habitId), provider);
          },
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDone
                  ? Colors.green
                  : isFuture
                  ? Colors.grey[200]
                  : Colors.red[50],
              borderRadius: BorderRadius.circular(8),
              border: isToday ? Border.all(color: Colors.blue, width: 2) : null,
            ),
            child: Center(
              child: Text(
                '${date.day}',
                style: TextStyle(
                  color: isDone
                      ? Colors.white
                      : isFuture
                      ? Colors.grey
                      : Colors.red[700],
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.grey[50],
      ),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 7,
        children: days,
      ),
    );
  }

  Widget _buildStatsRow(Map<String, dynamic> progress) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _statItem('${progress['completedDays'] ?? 0}', 'Bajarildi', Icons.check),
        _statItem('${(progress['percentage'] ?? 0).toStringAsFixed(1)}%', 'Foiz', Icons.percent),
        _statItem('${progress['currentStreak'] ?? 0} kun', 'Streak', Icons.whatshot),
      ],
    );
  }

  Widget _statItem(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue, size: 28),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}