import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../exercises/data/exercise_providers.dart';
import 'workout_repository.dart';

// Workout repository provider
final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final database = ref.watch(databaseProvider);

  return WorkoutRepository(database);
});

// Get all workout plans
final workoutPlansProvider = FutureProvider<List<WorkoutPlan>>((ref) {
  final repository = ref.watch(workoutRepositoryProvider);

  return repository.getAllPlans();
});

// Get exercises belonging to a specific plan
final workoutPlanExercisesProvider =
FutureProvider.family<List<TypedResult>, int>((ref, planId) {
  final repository = ref.watch(workoutRepositoryProvider);

  return repository.getExercisesForPlan(planId);
});
