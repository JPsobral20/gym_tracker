import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../exercises/data/exercise_providers.dart';
import '../data/workout_providers.dart';

class AddExercisesToPlanScreen extends ConsumerStatefulWidget {
  final WorkoutPlan plan;

  const AddExercisesToPlanScreen({
    super.key,
    required this.plan,
  });

  @override
  ConsumerState<AddExercisesToPlanScreen> createState() =>
      _AddExercisesToPlanScreenState();
}

class _AddExercisesToPlanScreenState
    extends ConsumerState<AddExercisesToPlanScreen> {
  final Map<int, Map<String, int>> _selectedExercises = {};

  String _searchQuery = '';
  String _selectedMuscleGroup = 'All';

  static const List<String> _muscleGroups = [
    'All',
    'Chest',
    'Back',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Legs',
    'Glutes',
    'Abs',
    'Forearms',
    'Other',
  ];


  Widget _buildSettingDropdown({
    required String label,
    required int value,
    required List<int> options,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        DropdownButton<int>(
          value: value,
          isExpanded: true,
          items: options.map((number) {
            return DropdownMenuItem<int>(
              value: number,
              child: Text('$number'),
            );
          }).toList(),
          onChanged: (newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
        ),
      ],
    );
  }


  Future<void> _saveExercises() async {
    if (_selectedExercises.isEmpty) return;

    final hasInvalidReps = _selectedExercises.values.any(
          (settings) => settings['minReps']! > settings['maxReps']!,
    );

    if (hasInvalidReps) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Maximum reps cannot be lower than minimum reps.',
          ),
        ),
      );
      return;
    }

    final repository = ref.read(workoutRepositoryProvider);
    final existingExercises = await repository.getExercisesForPlan(
      widget.plan.id,
    );

    var position = existingExercises.length;

    for (final entry in _selectedExercises.entries) {
      final settings = entry.value;

      await repository.addExerciseToPlan(
        workoutPlanId: widget.plan.id,
        exerciseId: entry.key,
        position: position,
        targetSets: settings['sets']!,
        minReps: settings['minReps']!,
        maxReps: settings['maxReps']!,
      );

      position++;
    }

    ref.invalidate(workoutPlanExercisesProvider(widget.plan.id));

    if (!mounted) return;
    Navigator.of(context).pop();
  }


  @override
  Widget build(BuildContext context) {
    final exercisesAsync = ref.watch(exercisesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Exercises',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() => _searchQuery = '');
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _muscleGroups.length,
              itemBuilder: (context, index) {
                final muscleGroup = _muscleGroups[index];
                final isSelected = _selectedMuscleGroup == muscleGroup;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(muscleGroup),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedMuscleGroup = muscleGroup;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: exercisesAsync.when(
              data: (exercises) {
                final filteredExercises = exercises.where((exercise) {
                  final matchesSearch = exercise.name
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase());

                  final matchesMuscleGroup =
                      _selectedMuscleGroup == 'All' ||
                          exercise.muscleGroup == _selectedMuscleGroup;

                  return matchesSearch && matchesMuscleGroup;
                }).toList();

                if (filteredExercises.isEmpty) {
                  return const Center(
                    child: Text(
                      'No exercises found.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredExercises.length,

                  itemBuilder: (context, index) {
                    final exercise = filteredExercises[index];
                    final isSelected =
                    _selectedExercises.containsKey(exercise.id);

                    final settings = _selectedExercises[exercise.id];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: isSelected,
                              onChanged: (selected) {
                                setState(() {
                                  if (selected == true) {
                                    _selectedExercises[exercise.id] = {
                                      'sets': 3,
                                      'minReps': 8,
                                      'maxReps': 12,
                                    };
                                  } else {
                                    _selectedExercises.remove(exercise.id);
                                  }
                                });
                              },
                              title: Text(
                                exercise.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '${exercise.muscleGroup} • ${exercise.equipment}',
                              ),
                              controlAffinity: ListTileControlAffinity.trailing,
                            ),
                            if (isSelected && settings != null) ...[
                              const Divider(),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildSettingDropdown(
                                      label: 'Sets',
                                      value: settings['sets']!,
                                      options: List.generate(10, (i) => i + 1),
                                      onChanged: (value) {
                                        setState(() => settings['sets'] = value);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildSettingDropdown(
                                      label: 'Min Reps',
                                      value: settings['minReps']!,
                                      options: List.generate(30, (i) => i + 1),
                                      onChanged: (value) {
                                        setState(() => settings['minReps'] = value);
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildSettingDropdown(
                                      label: 'Max Reps',
                                      value: settings['maxReps']!,
                                      options: List.generate(30, (i) => i + 1),
                                      onChanged: (value) {
                                        setState(() => settings['maxReps'] = value);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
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
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _selectedExercises.isEmpty
                ? null
                : _saveExercises,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'Add ${_selectedExercises.length} Exercises',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
