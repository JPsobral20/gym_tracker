import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../exercises/data/exercise_providers.dart';
import 'workout_session_repository.dart';

final workoutSessionRepositoryProvider =
Provider<WorkoutSessionRepository>((ref) {
  final database = ref.watch(databaseProvider);

  return WorkoutSessionRepository(database);
});

final workoutSessionsProvider =
FutureProvider<List<WorkoutSession>>((ref) {
  final repository = ref.watch(workoutSessionRepositoryProvider);

  return repository.getAllSessions();
});

final workoutSessionProvider =
FutureProvider.family<WorkoutSession?, int>((ref, sessionId) {
  final repository = ref.watch(workoutSessionRepositoryProvider);

  return repository.getSession(sessionId);
});

final sessionExercisesProvider =
FutureProvider.family<List<TypedResult>, int>((ref, sessionId) {
  final repository = ref.watch(workoutSessionRepositoryProvider);

  return repository.getExercisesForSession(sessionId);
});

final sessionSetsProvider =
FutureProvider.family<List<WorkoutSet>, int>((ref, sessionExerciseId) {
  final repository = ref.watch(workoutSessionRepositoryProvider);

  return repository.getSets(sessionExerciseId);
});
