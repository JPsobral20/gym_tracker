import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class ExerciseRepository {
  final AppDatabase database;

  ExerciseRepository(this.database);

  // Get all exercises
  Future<List<Exercise>> getAllExercises() {
    return database.select(database.exercises).get();
  }

  // Add a new exercise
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
      ),
    );
  }

  // Update an exercise
  Future<bool> updateExercise(Exercise exercise) {
    return database.update(database.exercises).replace(exercise);
  }

  // Delete an exercise
  Future<int> deleteExercise(int id) {
    return (database.delete(database.exercises)
      ..where((table) => table.id.equals(id)))
        .go();
  }
}