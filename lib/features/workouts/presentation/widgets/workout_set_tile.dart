
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/workout_session_providers.dart';

class WorkoutSetTile extends ConsumerStatefulWidget {
  final int sessionExerciseId;
  final int setId;
  final int setNumber;
  final int initialReps;
  final double initialWeight;
  final bool initiallyCompleted;

  const WorkoutSetTile({
    super.key,
    required this.sessionExerciseId,
    required this.setId,
    required this.setNumber,
    required this.initialReps,
    required this.initialWeight,
    required this.initiallyCompleted,
  });

  @override
  ConsumerState<WorkoutSetTile> createState() => _WorkoutSetTileState();
}

class _WorkoutSetTileState extends ConsumerState<WorkoutSetTile> {
  late final TextEditingController _repsController;
  late final TextEditingController _weightController;

  late bool _isCompleted;

  @override
  void initState() {
    super.initState();

    _repsController = TextEditingController(
      text: widget.initialReps.toString(),
    );

    _weightController = TextEditingController(
      text: widget.initialWeight.toString(),
    );

    _isCompleted = widget.initiallyCompleted;
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _saveSet() async {
    final reps = int.tryParse(_repsController.text);
    final weight = double.tryParse(
      _weightController.text.replaceAll(',', '.'),
    );

    if (reps == null || reps < 0 || weight == null || weight < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid reps and weight.'),
        ),
      );
      return;
    }

    try {
      final repository = ref.read(workoutSessionRepositoryProvider);

      final success = await repository.updateSet(
        setId: widget.setId,
        reps: reps,
        weight: weight,
        isCompleted: _isCompleted,
      );

      if (!mounted) return;

      if (success) {
        ref.invalidate(sessionSetsProvider(widget.sessionExerciseId));
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save set: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              '${widget.setNumber}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: _repsController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (_) => _saveSet(),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (_) => _saveSet(),
            ),
          ),
          const SizedBox(width: 8),
          Checkbox(
            value: _isCompleted,
            onChanged: (value) {
              setState(() {
                _isCompleted = value ?? false;
              });

              _saveSet();
            },
          ),
        ],
      ),
    );
  }
}
