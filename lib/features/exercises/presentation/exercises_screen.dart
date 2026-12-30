import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/exercise_providers.dart';
import 'add_exercise_screen.dart';

class ExercisesScreen extends ConsumerStatefulWidget {
  const ExercisesScreen({super.key});

  @override
  ConsumerState<ExercisesScreen> createState() =>
      _ExercisesScreenState();
}

class _ExercisesScreenState extends ConsumerState<ExercisesScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _selectedTab = 'All';
  String _selectedMuscleGroup = 'All';

  final List<String> _muscleGroups = [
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
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercisesAsync = ref.watch(exercisesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Exercises',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddExerciseScreen(),
            ),
          );

          ref.invalidate(exercisesProvider);
        },
        child: const Icon(Icons.add),
      ),
      body: exercisesAsync.when(
        data: (exercises) {
          final filteredExercises = exercises.where((exercise) {
            final matchesTab = switch (_selectedTab) {
              'Default' => exercise.isDefault,
              'Custom' => !exercise.isDefault,
              _ => true,
            };

            final matchesMuscle =
                _selectedMuscleGroup == 'All' ||
                    exercise.muscleGroup == _selectedMuscleGroup;

            final matchesSearch = exercise.name
                .toLowerCase()
                .contains(_searchController.text.toLowerCase());

            return matchesTab && matchesMuscle && matchesSearch;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search exercises...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                        : null,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: ['All', 'Default', 'Custom'].map((tab) {
                    final selected = _selectedTab == tab;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ChoiceChip(
                          label: Center(child: Text(tab)),
                          selected: selected,
                          onSelected: (_) {
                            setState(() => _selectedTab = tab);
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: _muscleGroups.map((group) {
                    final selected = _selectedMuscleGroup == group;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(group),
                        selected: selected,
                        onSelected: (_) {
                          setState(() {
                            _selectedMuscleGroup = group;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: filteredExercises.isEmpty
                    ? const Center(
                  child: Text(
                    'No exercises found.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                  itemCount: filteredExercises.length,
                  itemBuilder: (context, index) {
                    final exercise = filteredExercises[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.15),
                          child: Icon(
                            Icons.fitness_center,
                            color: Theme.of(context)
                                .colorScheme
                                .primary,
                          ),
                        ),
                        title: Text(
                          exercise.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${exercise.muscleGroup} • ${exercise.equipment}',
                        ),
                        trailing: exercise.isDefault
                            ? const Tooltip(
                          message: 'Default exercise',
                          child: Icon(
                            Icons.verified,
                            color: Colors.grey,
                            size: 20,
                          ),
                        )
                            : const Tooltip(
                          message: 'Custom exercise',
                          child: Icon(
                            Icons.person_outline,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Text('Error loading exercises: $error'),
        ),
      ),
    );
  }
}
