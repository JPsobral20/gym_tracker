import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../exercises/data/exercise_providers.dart';
import '../data/workout_session_providers.dart';
import 'widgets/workout_set_tile.dart';
import 'add_exercise_to_session_screen.dart';

class WorkoutSessionScreen extends ConsumerWidget {
  final int sessionId;
  final WorkoutPlan? plan;

  const WorkoutSessionScreen({
    super.key,
    required this.sessionId,
    this.plan,
  });

  Future<void> _finishWorkout(
      BuildContext context,
      WidgetRef ref,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finish Workout?'),
        content: const Text(
          'Are you sure you want to finish this workout?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Finish'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final repository = ref.read(workoutSessionRepositoryProvider);

      await repository.finishWorkout(sessionId);

      ref.invalidate(workoutSessionsProvider);
      ref.invalidate(workoutSessionProvider(sessionId));

      if (!context.mounted) return;

      Navigator.of(context).pop();
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not finish workout: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(
      workoutSessionProvider(sessionId),
    );

    final exercisesAsync = ref.watch(
      sessionExercisesProvider(sessionId),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(plan?.name ?? 'Free Workout'),
      ),
      body: sessionAsync.when(
        data: (session) {
          if (session == null) {
            return const Center(
              child: Text('Workout session not found.'),
            );
          }

          return exercisesAsync.when(
            data: (exercises) {
              if (exercises.isEmpty) {
                return const Center(
                  child: Text(
                    'No exercises added yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: exercises.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final result = exercises[index];

                  final exercise = result.readTable(
                    ref.read(databaseProvider).exercises,
                  );

                  final sessionExercise = result.readTable(
                    ref.read(databaseProvider).workoutSessionExercises,
                  );

                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      initiallyExpanded: false,
                      shape: const Border(),
                      collapsedShape: const Border(),
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      title: Text(
                        '${index + 1}. ${exercise.name}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${exercise.muscleGroup} • ${exercise.equipment}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      children: [
                        const SizedBox(height: 8),
                        const Row(
                          children: [
                            SizedBox(
                              width: 48,
                              child: Text(
                                'Set',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  'Reps',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Center(
                                child: Text(
                                  'Weight (kg)',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 48),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _SessionSetsList(
                          sessionExerciseId: sessionExercise.id,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, stackTrace) => Center(
              child: Text('Could not load exercises: $error'),
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Text('Error: $error'),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AddExerciseToSessionScreen(
                          sessionId: sessionId,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Exercise'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _finishWorkout(context, ref),
                  icon: const Icon(Icons.check),
                  label: const Text('Finish Workout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionSetsList extends ConsumerWidget {
  final int sessionExerciseId;

  const _SessionSetsList({
    required this.sessionExerciseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setsAsync = ref.watch(
      sessionSetsProvider(sessionExerciseId),
    );

    return setsAsync.when(
      data: (sets) {
        if (sets.isEmpty) {
          return const Text(
            'No sets recorded.',
            style: TextStyle(color: Colors.grey),
          );
        }

        return Column(
          children: sets.map((set) {
            return WorkoutSetTile(
              key: ValueKey(set.id),
              sessionExerciseId: sessionExerciseId,
              setId: set.id,
              setNumber: set.setNumber,
              initialReps: set.reps,
              initialWeight: set.weight,
              initiallyCompleted: set.isCompleted,
            );
          }).toList(),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stackTrace) => Text(
        'Could not load sets: $error',
      ),
    );
  }
}
