class HabitModel {
  final String id;
  final String name;
  final int streak;
  final List<DateTime> completionDates;

  HabitModel({
    required this.id,
    required this.name,
    this.streak = 0,
    this.completionDates = const [],
  });
}
