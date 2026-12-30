import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class WorkoutSessionRepository {
  final AppDatabase database;

  WorkoutSessionRepository(this.database);

  // Start a workout session
  Future<int> startWorkout({
    int? workoutPlanId,
  }) {
    return database.into(database.workoutSessions).insert(
      WorkoutSessionsCompanion.insert(
        workoutPlanId: Value(workoutPlanId),
      ),
    );
  }

  // Finish a workout session
  Future<void> finishWorkout(int sessionId) async {
    await (database.update(database.workoutSessions)
      ..where((table) => table.id.equals(sessionId)))
        .write(
      WorkoutSessionsCompanion(
        endedAt: Value(DateTime.now()),
      ),
    );
  }

  // Get all workout sessions
  Future<List<WorkoutSession>> getAllSessions() {
    return (database.select(database.workoutSessions)
      ..orderBy([
            (table) => OrderingTerm.desc(table.startedAt),
      ]))
        .get();
  }

  // Get a workout session by ID
  Future<WorkoutSession?> getSession(int sessionId) {
    return (database.select(database.workoutSessions)
      ..where((table) => table.id.equals(sessionId)))
        .getSingleOrNull();
  }

  // Add an exercise to a workout session
  Future<int> addExerciseToSession({
    required int sessionId,
    required int exerciseId,
    required int position,
  }) {
    return database.into(database.workoutSessionExercises).insert(
      WorkoutSessionExercisesCompanion.insert(
        workoutSessionId: sessionId,
        exerciseId: exerciseId,
        position: position,
      ),
    );
  }

  // Get exercises from a workout session
  Future<List<TypedResult>> getExercisesForSession(int sessionId) {
    final query = database.select(database.workoutSessionExercises).join([
      innerJoin(
        database.exercises,
        database.workoutSessionExercises.exerciseId
            .equalsExp(database.exercises.id),
      ),
    ])
      ..where(
        database.workoutSessionExercises.workoutSessionId.equals(sessionId),
      )
      ..orderBy([
        OrderingTerm.asc(database.workoutSessionExercises.position),
      ]);

    return query.get();
  }

  // Add a set to a session exercise
  Future<int> addSet({
    required int sessionExerciseId,
    required int setNumber,
    int reps = 0,
    double weight = 0,
  }) {
    return database.into(database.workoutSets).insert(
      WorkoutSetsCompanion.insert(
        sessionExerciseId: sessionExerciseId,
        setNumber: setNumber,
        reps: Value(reps),
        weight: Value(weight),
      ),
    );
  }

  // Get sets for a session exercise
  Future<List<WorkoutSet>> getSets(int sessionExerciseId) {
    return (database.select(database.workoutSets)
      ..where(
            (table) => table.sessionExerciseId.equals(sessionExerciseId),
      )
      ..orderBy([
            (table) => OrderingTerm.asc(table.setNumber),
      ]))
        .get();
  }

  // Update a set
  Future<bool> updateSet({
    required int setId,
    required int reps,
    required double weight,
    required bool isCompleted,
  }) async {
    return (await (database.update(database.workoutSets)
      ..where((table) => table.id.equals(setId)))
        .write(
      WorkoutSetsCompanion(
        reps: Value(reps),
        weight: Value(weight),
        isCompleted: Value(isCompleted),
      ),
    )) > 0;
  }


  // Start a workout and copy exercises from its plan
  Future<int> startWorkoutFromPlan(int planId) async {
    return database.transaction(() async {
      final sessionId = await startWorkout(
        workoutPlanId: planId,
      );

      final planExercises = await (database.select(
        database.workoutPlanExercises,
      )
        ..where((table) => table.workoutPlanId.equals(planId))
        ..orderBy([
              (table) => OrderingTerm.asc(table.position),
        ])).get();

      for (var i = 0; i < planExercises.length; i++) {
        final planExercise = planExercises[i];

        final sessionExerciseId = await addExerciseToSession(
          sessionId: sessionId,
          exerciseId: planExercise.exerciseId,
          position: i,
        );

        for (var setNumber = 1;
        setNumber <= planExercise.targetSets;
        setNumber++) {
          await addSet(
            sessionExerciseId: sessionExerciseId,
            setNumber: setNumber,
            reps: planExercise.minReps,
          );
        }
      }

      return sessionId;
    });
  }
}
