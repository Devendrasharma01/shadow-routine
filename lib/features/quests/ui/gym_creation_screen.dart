import 'package:flutter/material.dart';

class GymCreationScreen extends StatelessWidget {
  const GymCreationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('OPEN NEW INSTANCE GATE'),
        backgroundColor: Colors.black,
      ),
      body: const Center(
        child: Text(
          'Dungeon Gate Initialization...',
          style: TextStyle(color: Colors.white, letterSpacing: 2),
        ),
      ),
    );
  }
}
