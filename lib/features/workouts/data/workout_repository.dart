import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class WorkoutRepository {
  final AppDatabase database;

  WorkoutRepository(this.database);

  // Get all workout plans
  Future<List<WorkoutPlan>> getAllPlans() {
    return (database.select(database.workoutPlans)
      ..orderBy([
            (table) => OrderingTerm.desc(table.createdAt),
      ]))
        .get();
  }

  // Create a workout plan
  Future<int> createPlan({
    required String name,
    String? description,
  }) {
    return database.into(database.workoutPlans).insert(
      WorkoutPlansCompanion.insert(
        name: name,
        description: Value(description),
      ),
    );
  }

  // Update a workout plan
  Future<bool> updatePlan({
    required int id,
    required String name,
    String? description,
  }) async {
    return (await (database.update(database.workoutPlans)
      ..where((table) => table.id.equals(id)))
        .write(
      WorkoutPlansCompanion(
        name: Value(name),
        description: Value(description),
      ),
    )) > 0;
  }

  // Delete a workout plan
  Future<int> deletePlan(int id) {
    return (database.delete(database.workoutPlans)
      ..where((table) => table.id.equals(id)))
        .go();
  }

  // Get exercises belonging to a workout plan

  Future<List<TypedResult>> getExercisesForPlan(int planId) async {
    final query = database.select(database.workoutPlanExercises).join([
      innerJoin(
        database.exercises,
        database.workoutPlanExercises.exerciseId
            .equalsExp(database.exercises.id),
      ),
    ])
      ..where(
        database.workoutPlanExercises.workoutPlanId.equals(planId),
      )
      ..orderBy([
        OrderingTerm.asc(database.workoutPlanExercises.position),
      ]);

    return query.get();
  }


  // Add an exercise to a workout plan
  Future<int> addExerciseToPlan({
    required int workoutPlanId,
    required int exerciseId,
    required int position,
    int targetSets = 3,
    int minReps = 8,
    int maxReps = 12,
  }) {
    return database.into(database.workoutPlanExercises).insert(
      WorkoutPlanExercisesCompanion.insert(
        workoutPlanId: workoutPlanId,
        exerciseId: exerciseId,
        position: position,
        targetSets: Value(targetSets),
        minReps: Value(minReps),
        maxReps: Value(maxReps),
      ),
    );
  }

  // Remove an exercise from a workout plan
  Future<int> removeExerciseFromPlan({
    required int workoutPlanId,
    required int exerciseId,
  }) {
    return (database.delete(database.workoutPlanExercises)
      ..where(
            (table) =>
        table.workoutPlanId.equals(workoutPlanId) &
        table.exerciseId.equals(exerciseId),
      ))
        .go();
  }
}
