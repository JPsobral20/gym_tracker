import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../exercises/data/exercise_providers.dart';
import '../data/workout_providers.dart';
import '../data/workout_session_providers.dart';
import 'add_exercises_to_plan_screen.dart';
import 'workout_session_screen.dart';

class WorkoutPlanDetailsScreen extends ConsumerWidget {
  final WorkoutPlan plan;

  const WorkoutPlanDetailsScreen({
    super.key,
    required this.plan,
  });

  Future<void> _startWorkout(
      BuildContext context,
      WidgetRef ref,
      ) async {
    try {
      final repository = ref.read(workoutSessionRepositoryProvider);

      final sessionId = await repository.startWorkoutFromPlan(plan.id);

      ref.invalidate(workoutSessionsProvider);

      if (!context.mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WorkoutSessionScreen(
            sessionId: sessionId,
            plan: plan,
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not start workout: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercisesAsync =
    ref.watch(workoutPlanExercisesProvider(plan.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          plan.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (plan.description != null &&
                plan.description!.isNotEmpty) ...[
              Text(
                plan.description!,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
            ],
            const Text(
              'Exercises',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: exercisesAsync.when(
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
                    itemCount: exercises.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final result = exercises[index];

                      final exercise = result.readTable(
                        ref.read(databaseProvider).exercises,
                      );

                      final planExercise = result.readTable(
                        ref.read(databaseProvider).workoutPlanExercises,
                      );

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text('${index + 1}'),
                          ),
                          title: Text(
                            exercise.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${exercise.muscleGroup} • ${exercise.equipment}\n'
                                '${planExercise.targetSets} sets • '
                                '${planExercise.minReps}-${planExercise.maxReps} reps',
                          ),
                          isThreeLine: true,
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
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _startWorkout(context, ref),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Workout'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AddExercisesToPlanScreen(
                        plan: plan,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Exercises'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
