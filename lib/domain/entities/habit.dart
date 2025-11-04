class Habit {
  final String id;
  final String name;
  final Map<DateTime, bool> completionDates;  // Date -> done or not

  Habit({
    required this.id,
    required this.name,
    Map<DateTime, bool>? completionDates,
  }) : completionDates = completionDates ?? {};

  Habit copyWith({
    String? id,
    String? name,
    Map<DateTime, bool>? completionDates,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      completionDates: completionDates ?? Map.from(this.completionDates),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'completionDates': completionDates.map((key, value) => MapEntry(key.toIso8601String(), value)),
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      name: json['name'],
      completionDates: (json['completionDates'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(DateTime.parse(key), value as bool),
      ),
    );
  }
}