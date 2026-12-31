import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NewExerciseModal extends StatefulWidget {
  final Color accentColor;

  const NewExerciseModal({super.key, required this.accentColor});

  @override
  State<NewExerciseModal> createState() => _NewExerciseModalState();
}

class _NewExerciseModalState extends State<NewExerciseModal> {
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _repsController = TextEditingController();
  int _sets = 4;
  int _rpe = 8;

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0E12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.accentColor.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.accentColor.withValues(alpha: 0.1),
              blurRadius: 20,
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '[ REGISTER NEW SYSTEM DIRECTIVE ]',
                style: TextStyle(
                  color: widget.accentColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 30),

              _buildInputField(
                'EXERCISE NAME',
                _nameController,
                'e.g., LEG PRESS',
              ),
              const SizedBox(height: 20),
              _buildInputField(
                'TARGET MUSCLE',
                _targetController,
                'e.g., QUADS',
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _buildInputField(
                      'REPS RANGE',
                      _repsController,
                      'e.g., 8-10',
                    ),
                  ),
                  const SizedBox(width: 15),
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
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller,
    String hint,
  ) {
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
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white10, fontSize: 12),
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
          'TARGET RPE',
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
        if (_nameController.text.isEmpty) return;
        HapticFeedback.heavyImpact();
        Navigator.pop(context, {
          'name': _nameController.text.trim().toUpperCase(),
          'target': _targetController.text.trim().toUpperCase(),
          'reps': _repsController.text.trim(),
          'sets': _sets,
          'rpe': _rpe,
        });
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
            '[ AUTHORIZE PROTOCOL INITIALIZATION ]',
            style: TextStyle(
              color: widget.accentColor,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
