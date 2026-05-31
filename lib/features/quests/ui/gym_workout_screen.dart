import 'package:flutter/material.dart';

class GymWorkoutScreen extends StatelessWidget {
  const GymWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('INSTANCE DUNGEON: GYM WORKOUT'),
        backgroundColor: Colors.black,
      ),
      body: const Center(
        child: Text(
          'High-Intensity Training Zone',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
