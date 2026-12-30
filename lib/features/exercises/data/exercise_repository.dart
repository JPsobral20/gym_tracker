import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class ExerciseRepository {
  final AppDatabase database;

  ExerciseRepository(this.database);

  // Get all exercises
  Future<List<Exercise>> getAllExercises() {
    return database.select(database.exercises).get();
  }

  // Get default exercises
  Future<List<Exercise>> getDefaultExercises() {
    return (database.select(database.exercises)
      ..where((table) => table.isDefault.equals(true)))
        .get();
  }

  // Get custom exercises
  Future<List<Exercise>> getCustomExercises() {
    return (database.select(database.exercises)
      ..where((table) => table.isDefault.equals(false)))
        .get();
  }

  // Filter exercises by muscle group
  Future<List<Exercise>> getExercisesByMuscleGroup(
      String muscleGroup,
      ) {
    return (database.select(database.exercises)
      ..where((table) => table.muscleGroup.equals(muscleGroup)))
        .get();
  }

  // Add a custom exercise
  Future<int> addExercise({
    required String name,
    required String muscleGroup,
    String equipment = 'None',
    String? notes,
  }) {
    return database.into(database.exercises).insert(
      ExercisesCompanion.insert(
        name: name,
        muscleGroup: muscleGroup,
        equipment: Value(equipment),
        notes: Value(notes),
        isDefault: const Value(false),
      ),
    );
  }

  // Update a custom exercise
  Future<bool> updateExercise(Exercise exercise) async {
    if (exercise.isDefault) {
      return false;
    }

    return database.update(database.exercises).replace(exercise);
  }

  // Delete a custom exercise
  Future<int> deleteExercise(int id) async {
    final exercise = await (database.select(database.exercises)
      ..where((table) => table.id.equals(id)))
        .getSingleOrNull();

    if (exercise == null || exercise.isDefault) {
      return 0;
    }

    return (database.delete(database.exercises)
      ..where((table) => table.id.equals(id)))
        .go();
  }
}
