import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import 'exercise_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();

  ref.onDispose(database.close);

  return database;
});

final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  final database = ref.watch(databaseProvider);

  return ExerciseRepository(database);
});

final exercisesProvider = FutureProvider<List<Exercise>>((ref) {
  final repository = ref.watch(exerciseRepositoryProvider);

  return repository.getAllExercises();
});