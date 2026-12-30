import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../exercises/data/exercise_providers.dart';
import '../data/workout_session_providers.dart';

class AddExerciseToSessionScreen extends ConsumerWidget {
  final int sessionId;

  const AddExerciseToSessionScreen({
    super.key,
    required this.sessionId,
  });

  Future<void> _addExercise(
      BuildContext context,
      WidgetRef ref,
      int exerciseId,
      ) async {
    try {
      final repository = ref.read(workoutSessionRepositoryProvider);

      final currentExercises = await repository.getExercisesForSession(
        sessionId,
      );

      final alreadyAdded = currentExercises.any(
            (result) =>
        result.readTable(
          ref.read(databaseProvider).workoutSessionExercises,
        ).exerciseId ==
            exerciseId,
      );

      if (alreadyAdded) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This exercise is already in your workout.'),
          ),
        );
        return;
      }

      final sessionExerciseId = await repository.addExerciseToSession(
        sessionId: sessionId,
        exerciseId: exerciseId,
        position: currentExercises.length,
      );

      for (var setNumber = 1; setNumber <= 3; setNumber++) {
        await repository.addSet(
          sessionExerciseId: sessionExerciseId,
          setNumber: setNumber,
        );
      }

      ref.invalidate(sessionExercisesProvider(sessionId));

      if (!context.mounted) return;

      Navigator.of(context).pop();
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not add exercise: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercisesAsync = ref.watch(exercisesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Exercise'),
      ),
      body: exercisesAsync.when(
        data: (exercises) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: exercises.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final exercise = exercises[index];

              return Card(
                child: ListTile(
                  title: Text(
                    exercise.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${exercise.muscleGroup} • ${exercise.equipment}',
                  ),
                  trailing: const Icon(Icons.add),
                  onTap: () => _addExercise(
                    context,
                    ref,
                    exercise.id,
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => const Center(
          child: Text('Could not load exercises.'),
        ),
      ),
    );
  }
}
