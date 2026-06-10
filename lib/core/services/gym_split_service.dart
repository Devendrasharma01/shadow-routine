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
        return 'PUSH DAY';
      case WorkoutSplit.pull:
        return 'PULL DAY';
      case WorkoutSplit.legs:
        return 'LEG DAY';
      case WorkoutSplit.recovery:
        return 'RECOVERY';
      case WorkoutSplit.upperHypertrophy:
        return 'UPPER HYPERTROPHY';
      case WorkoutSplit.lowerPower:
        return 'LOWER POWER';
      case WorkoutSplit.rest:
        return 'REST GATE';
    }
  }

  Map<String, String> getRestRules(WorkoutSplit split) {
    if (split == WorkoutSplit.rest) return {};
    return {'Compound': '90–120 sec', 'Isolation': '45–60 sec'};
  }

  List<Map<String, dynamic>> getExercisesForRank(
    String rank,
    WorkoutSplit split,
  ) {
    final prefix = rank == 'S'
        ? 'HEAVY '
        : rank == 'C'
        ? 'STANDARD '
        : 'LIGHT ';
    final int sets = rank == 'S'
        ? 5
        : rank == 'C'
        ? 4
        : 3;
    final String reps = rank == 'S' ? '4-6' : '8-10';
    final int rpe = rank == 'S' ? 9 : 8;

    switch (split) {
      case WorkoutSplit.push:
        return [
          {
            'name': '${prefix}BENCH PRESS',
            'target': 'CHEST',
            'sets': sets,
            'reps': reps,
            'rpe': rpe,
            'type': 'compound',
          },
          {
            'name': '${prefix}OVERHEAD PRESS',
            'target': 'SHOULDERS',
            'sets': sets,
            'reps': reps,
            'rpe': rpe,
            'type': 'compound',
          },
          {
            'name': '${prefix}DIPS',
            'target': 'TRICEPS',
            'sets': 3,
            'reps': '10-12',
            'rpe': 8,
            'type': 'isolation',
          },
        ];
      case WorkoutSplit.pull:
        return [
          {
            'name': '${prefix}DEADLIFT',
            'target': 'BACK',
            'sets': sets,
            'reps': '3-5',
            'rpe': rpe,
            'type': 'compound',
          },
          {
            'name': '${prefix}PULL-UPS',
            'target': 'LATS',
            'sets': 4,
            'reps': 'AMRAP',
            'rpe': 9,
            'type': 'compound',
          },
          {
            'name': '${prefix}BARBELL ROWS',
            'target': 'MID BACK',
            'sets': sets,
            'reps': reps,
            'rpe': rpe,
            'type': 'compound',
          },
        ];
      case WorkoutSplit.legs:
        return [
          {
            'name': '${prefix}BARBELL SQUAT',
            'target': 'QUADS + GLUTES',
            'sets': sets,
            'reps': reps,
            'rpe': rpe,
            'type': 'compound',
          },
          {
            'name': '${prefix}LEG PRESS',
            'target': 'QUADS',
            'sets': sets,
            'reps': '10-12',
            'rpe': 8,
            'type': 'compound',
          },
          {
            'name': '${prefix}LUNGES',
            'target': 'GLUTES',
            'sets': 3,
            'reps': '12 each',
            'rpe': 7,
            'type': 'isolation',
          },
        ];
      case WorkoutSplit.recovery:
        return [
          {
            'name': 'L-SITS',
            'target': 'ABS',
            'sets': 3,
            'reps': '30 SEC',
            'rpe': 8,
            'type': 'isolation',
          },
          {
            'name': 'PLANK HOLD',
            'target': 'CORE',
            'sets': 3,
            'reps': '60 SEC',
            'rpe': 7,
            'type': 'isolation',
          },
          {
            'name': 'BRISK WALK',
            'target': 'CARDIO',
            'sets': 1,
            'reps': '20 MIN',
            'rpe': 5,
            'type': 'isolation',
          },
        ];
      default:
        return [];
    }
  }
}
