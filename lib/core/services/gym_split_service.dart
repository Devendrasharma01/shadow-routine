enum WorkoutSplit {
  push,
  pull,
  legs,
  recovery,
  upperHypertrophy,
  lowerPower,
  rest,
}

class GymSplitService {
  static final GymSplitService instance = GymSplitService._internal();
  factory GymSplitService() => instance;
  GymSplitService._internal();

  WorkoutSplit getCurrentSplit() {
    final int weekday = DateTime.now().weekday;
    switch (weekday) {
      case DateTime.monday:
        return WorkoutSplit.push;
      case DateTime.tuesday:
        return WorkoutSplit.pull;
      case DateTime.wednesday:
        return WorkoutSplit.legs;
      case DateTime.thursday:
        return WorkoutSplit.recovery;
      case DateTime.friday:
        return WorkoutSplit.upperHypertrophy;
      case DateTime.saturday:
        return WorkoutSplit.lowerPower;
      case DateTime.sunday:
      default:
        return WorkoutSplit.rest;
    }
  }

  String getSplitLabel(WorkoutSplit split) {
    switch (split) {
      case WorkoutSplit.push:
        return '[ PUSH DAY ] - Chest, Shoulders, Triceps';
      case WorkoutSplit.pull:
        return '[ PULL DAY ] - Back, Rear Delts, Biceps';
      case WorkoutSplit.legs:
        return '[ LEG DAY ] - Quads, Hamstrings, Calves';
      case WorkoutSplit.recovery:
        return '[ RECOVERY PROTOCOL ] - Abs & Cardio';
      case WorkoutSplit.upperHypertrophy:
        return '[ UPPER BODY HYPERTROPHY ] - Mass Build';
      case WorkoutSplit.lowerPower:
        return '[ LOWER BODY POWER ] - Progression';
      case WorkoutSplit.rest:
        return '[ REST GATE ] - Core Regeneration';
    }
  }

  List<String> getExercisesForRank(String rank, WorkoutSplit split) {
    // Simplified exercise generation for demonstration
    // In a real app, this would be a full database
    final prefix = rank == 'S'
        ? 'Heavy '
        : rank == 'C'
        ? 'Standard '
        : 'Light ';

    switch (split) {
      case WorkoutSplit.push:
        return [
          '${prefix}Bench Press',
          '${prefix}Overhead Press',
          '${prefix}Dips',
        ];
      case WorkoutSplit.pull:
        return [
          '${prefix}Deadlift',
          '${prefix}Pull-Ups',
          '${prefix}Barbell Rows',
        ];
      case WorkoutSplit.legs:
        return ['${prefix}Squats', '${prefix}Leg Press', '${prefix}Lunges'];
      case WorkoutSplit.recovery:
        return ['L-Sits', 'Plank Hold', 'Brisk Walk'];
      case WorkoutSplit.upperHypertrophy:
        return ['Incline DB Press', 'Lateral Raises', 'Skull Crushers'];
      case WorkoutSplit.lowerPower:
        return ['Deadlifts (Power)', 'Calf Raises', 'Bulgarian Split Squats'];
      case WorkoutSplit.rest:
        return [];
    }
  }
}
