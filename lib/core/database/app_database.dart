import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 100)();

  TextColumn get muscleGroup => text()();

  TextColumn get equipment =>
      text().withDefault(const Constant('None'))();

  TextColumn get notes => text().nullable()();

  BoolColumn get isDefault =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class WorkoutPlans extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 100)();

  TextColumn get description => text().nullable()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

class WorkoutPlanExercises extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get workoutPlanId => integer().references(
    WorkoutPlans,
    #id,
    onDelete: KeyAction.cascade,
  )();

  IntColumn get exerciseId => integer().references(
    Exercises,
    #id,
    onDelete: KeyAction.restrict,
  )();

  IntColumn get position => integer()();

  IntColumn get targetSets =>
      integer().withDefault(const Constant(3))();

  IntColumn get minReps =>
      integer().withDefault(const Constant(8))();

  IntColumn get maxReps =>
      integer().withDefault(const Constant(12))();
}

class WorkoutSessions extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get workoutPlanId => integer()
      .nullable()
      .references(
    WorkoutPlans,
    #id,
    onDelete: KeyAction.setNull,
  )();

  DateTimeColumn get startedAt =>
      dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get endedAt => dateTime().nullable()();

  TextColumn get notes => text().nullable()();
}

class WorkoutSessionExercises extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get workoutSessionId => integer().references(
    WorkoutSessions,
    #id,
    onDelete: KeyAction.cascade,
  )();

  IntColumn get exerciseId => integer().references(
    Exercises,
    #id,
    onDelete: KeyAction.restrict,
  )();

  IntColumn get position => integer()();
}

class WorkoutSets extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get sessionExerciseId => integer().references(
    WorkoutSessionExercises,
    #id,
    onDelete: KeyAction.cascade,
  )();

  IntColumn get setNumber => integer()();

  IntColumn get reps => integer().withDefault(const Constant(0))();

  RealColumn get weight => real().withDefault(const Constant(0.0))();

  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();
}

@DriftDatabase(
  tables: [
    Exercises,
    WorkoutPlans,
    WorkoutPlanExercises,
    WorkoutSessions,
    WorkoutSessionExercises,
    WorkoutSets,
  ],
)

class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'gym_tracker'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _insertDefaultExercises();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await customStatement(
          'ALTER TABLE exercises '
              'ADD COLUMN is_default INTEGER NOT NULL DEFAULT 0',
        );

        await _insertDefaultExercises();
      }

      if (from < 3) {
        await m.createTable(workoutPlans);
        await m.createTable(workoutPlanExercises);
      }
      if (from < 4) {
        await m.createTable(workoutSessions);
        await m.createTable(workoutSessionExercises);
        await m.createTable(workoutSets);
      }
    },
  );

  Future<void> _insertDefaultExercises() async {
    final existing = await (select(exercises)
      ..where((table) => table.isDefault.equals(true)))
        .get();

    if (existing.isNotEmpty) return;

    final defaultExercises = <ExercisesCompanion>[
      // CHEST
      _exercise('Bench Press', 'Chest', 'Barbell'),
      _exercise('Incline Bench Press', 'Chest', 'Barbell'),
      _exercise('Decline Bench Press', 'Chest', 'Barbell'),
      _exercise('Dumbbell Bench Press', 'Chest', 'Dumbbell'),
      _exercise('Incline Dumbbell Press', 'Chest', 'Dumbbell'),
      _exercise('Chest Fly', 'Chest', 'Machine'),
      _exercise('Cable Crossover', 'Chest', 'Cable'),
      _exercise('Push-ups', 'Chest', 'Bodyweight'),

      // BACK
      _exercise('Deadlift', 'Back', 'Barbell'),
      _exercise('Barbell Row', 'Back', 'Barbell'),
      _exercise('Dumbbell Row', 'Back', 'Dumbbell'),
      _exercise('Lat Pulldown', 'Back', 'Cable'),
      _exercise('Seated Cable Row', 'Back', 'Cable'),
      _exercise('Pull-ups', 'Back', 'Bodyweight'),
      _exercise('T-Bar Row', 'Back', 'Barbell'),

      // SHOULDERS
      _exercise('Overhead Press', 'Shoulders', 'Barbell'),
      _exercise('Dumbbell Shoulder Press', 'Shoulders', 'Dumbbell'),
      _exercise('Lateral Raises', 'Shoulders', 'Dumbbell'),
      _exercise('Front Raises', 'Shoulders', 'Dumbbell'),
      _exercise('Reverse Fly', 'Shoulders', 'Machine'),
      _exercise('Face Pulls', 'Shoulders', 'Cable'),

      // BICEPS
      _exercise('Barbell Curl', 'Biceps', 'Barbell'),
      _exercise('Dumbbell Curl', 'Biceps', 'Dumbbell'),
      _exercise('Hammer Curl', 'Biceps', 'Dumbbell'),
      _exercise('Preacher Curl', 'Biceps', 'Machine'),
      _exercise('Cable Curl', 'Biceps', 'Cable'),
      _exercise('Concentration Curl', 'Biceps', 'Dumbbell'),

      // TRICEPS
      _exercise('Tricep Pushdown', 'Triceps', 'Cable'),
      _exercise('Overhead Tricep Extension', 'Triceps', 'Cable'),
      _exercise('Skull Crushers', 'Triceps', 'Barbell'),
      _exercise('Close-Grip Bench Press', 'Triceps', 'Barbell'),
      _exercise('Dips', 'Triceps', 'Bodyweight'),

      // LEGS
      _exercise('Barbell Squat', 'Legs', 'Barbell'),
      _exercise('Front Squat', 'Legs', 'Barbell'),
      _exercise('Leg Press', 'Legs', 'Machine'),
      _exercise('Leg Extension', 'Legs', 'Machine'),
      _exercise('Leg Curl', 'Legs', 'Machine'),
      _exercise('Romanian Deadlift', 'Legs', 'Barbell'),
      _exercise('Lunges', 'Legs', 'Dumbbell'),
      _exercise('Calf Raises', 'Legs', 'Machine'),

      // GLUTES
      _exercise('Hip Thrust', 'Glutes', 'Barbell'),
      _exercise('Glute Bridge', 'Glutes', 'Bodyweight'),
      _exercise('Cable Kickbacks', 'Glutes', 'Cable'),
      _exercise('Bulgarian Split Squat', 'Glutes', 'Dumbbell'),
      _exercise('Hip Abduction', 'Glutes', 'Machine'),

      // ABS
      _exercise('Crunches', 'Abs', 'Bodyweight'),
      _exercise('Plank', 'Abs', 'Bodyweight'),
      _exercise('Leg Raises', 'Abs', 'Bodyweight'),
      _exercise('Cable Crunches', 'Abs', 'Cable'),
      _exercise('Russian Twists', 'Abs', 'Bodyweight'),

      // FOREARMS
      _exercise('Wrist Curls', 'Forearms', 'Dumbbell'),
      _exercise('Reverse Wrist Curls', 'Forearms', 'Dumbbell'),
      _exercise('Farmer Walk', 'Forearms', 'Dumbbell'),
      _exercise('Reverse Barbell Curl', 'Forearms', 'Barbell'),
      _exercise('Wrist Roller', 'Forearms', 'Other'),
    ];

    await batch((batch) {
      batch.insertAll(exercises, defaultExercises);
    });
  }

  ExercisesCompanion _exercise(
      String name,
      String muscleGroup,
      String equipment,
      ) {
    return ExercisesCompanion.insert(
      name: name,
      muscleGroup: muscleGroup,
      equipment: Value(equipment),
      isDefault: const Value(true),
    );
  }
}
