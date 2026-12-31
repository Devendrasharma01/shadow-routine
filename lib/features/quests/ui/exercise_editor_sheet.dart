import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExerciseEditorSheet extends StatefulWidget {
  final Map<String, dynamic> exercise;
  final Color accentColor;

  const ExerciseEditorSheet({
    super.key,
    required this.exercise,
    required this.accentColor,
  });

  @override
  State<ExerciseEditorSheet> createState() => _ExerciseEditorSheetState();
}

class _ExerciseEditorSheetState extends State<ExerciseEditorSheet> {
  late TextEditingController _nameController;
  late TextEditingController _targetController;
  late TextEditingController _repsController;
  late int _sets;
  late int _rpe;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.exercise['name']?.toString() ?? '',
    );
    _targetController = TextEditingController(
      text: widget.exercise['target']?.toString() ?? '',
    );
    _repsController = TextEditingController(
      text: _parseInitialReps(widget.exercise),
    );
    _sets = _parseInitialSets(widget.exercise).clamp(1, 10);
    _rpe = ((widget.exercise['rpe'] as num?)?.toInt() ?? 8).clamp(1, 10);
  }

  static int _parseInitialSets(Map<String, dynamic> exercise) {
    final rawSets = exercise['sets'];
    if (rawSets is num) return rawSets.toInt();

    final setsReps = exercise['sets_reps']?.toString();
    if (setsReps != null && setsReps.isNotEmpty) {
      final parts = setsReps.split(RegExp(r'[×x]'));
      if (parts.isNotEmpty) {
        final parsed = int.tryParse(parts.first.trim());
        if (parsed != null) return parsed;
      }
    }
    return 3;
  }

  static String _parseInitialReps(Map<String, dynamic> exercise) {
    final rawReps = exercise['reps'];
    if (rawReps != null) return rawReps.toString();

    final setsReps = exercise['sets_reps']?.toString();
    if (setsReps != null && setsReps.isNotEmpty) {
      final parts = setsReps.split(RegExp(r'[×x]'));
      if (parts.length > 1) {
        return parts.sublist(1).join('×').trim();
      }
    }
    return '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 25,
        top: 25,
        left: 25,
        right: 25,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E12),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: widget.accentColor, width: 2)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              '[ SYSTEM INTERFACE: CUSTOMIZE PROTOCOL ]',
              style: TextStyle(
                color: widget.accentColor,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 30),

            _buildInputField(
              'EXERCISE NAME',
              _nameController,
              errorText: _nameError,
              onChanged: (_) {
                if (_nameError != null) {
                  setState(() => _nameError = null);
                }
              },
            ),
            const SizedBox(height: 20),
            _buildInputField('TARGET MUSCLE', _targetController),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _buildInputField('REPS RANGE', _repsController),
                ),
                const SizedBox(width: 20),
                Expanded(child: _buildSetsSelector()),
              ],
            ),
            const SizedBox(height: 25),
            _buildRpeSelector(),
            const SizedBox(height: 40),

            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller, {
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            errorText: errorText,
            errorStyle: const TextStyle(
              color: Color(0xFFFF4B6B),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.03),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.white10),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: widget.accentColor.withValues(alpha: 0.5),
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFFFF4B6B)),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Color(0xFFFF4B6B)),
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSetsSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TOTAL SETS',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () =>
                    setState(() => _sets = (_sets > 1) ? _sets - 1 : 1),
                icon: const Icon(Icons.remove, color: Colors.white54, size: 18),
              ),
              Text(
                '$_sets',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              IconButton(
                onPressed: () =>
                    setState(() => _sets = (_sets < 10) ? _sets + 1 : 10),
                icon: const Icon(Icons.add, color: Colors.white54, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRpeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TARGET RPE (INTENSITY)',
          style: TextStyle(
            color: Colors.white38,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(10, (index) {
              final val = index + 1;
              final isSelected = _rpe == val;
              return GestureDetector(
                onTap: () => setState(() => _rpe = val),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? widget.accentColor.withValues(alpha: 0.1)
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? widget.accentColor : Colors.white10,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '$val',
                      style: TextStyle(
                        color: isSelected ? widget.accentColor : Colors.white24,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: () {
        final trimmedName = _nameController.text.trim();
        if (trimmedName.isEmpty) {
          setState(() => _nameError = '[ERROR: Exercise name is required]');
          return;
        }

        HapticFeedback.heavyImpact();
        // Preserve existing fields (such as 'type') while normalizing sets/reps.
        final updatedExercise = Map<String, dynamic>.from(widget.exercise)
          ..['name'] = trimmedName
          ..['target'] = _targetController.text.trim()
          ..['reps'] = _repsController.text.trim()
          ..['sets'] = _sets
          ..['rpe'] = _rpe;
        updatedExercise.remove('sets_reps');

        Navigator.pop(context, updatedExercise);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: widget.accentColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: widget.accentColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: widget.accentColor.withValues(alpha: 0.2),
              blurRadius: 15,
            ),
          ],
        ),
        child: Center(
          child: Text(
            '[ OVERWRITE SYSTEM DIRECTIVE ]',
            style: TextStyle(
              color: widget.accentColor,
              fontWeight: FontWeight.w900,
              fontSize: 14,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
