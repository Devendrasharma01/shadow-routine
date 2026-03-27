import 'package:flutter/material.dart';

class QuestCardWidget extends StatelessWidget {
  final String title;
  final String description;
  final String time;
  final bool isActive;
  final VoidCallback onStart;
  final VoidCallback onComplete;

  const QuestCardWidget({
    super.key,
    required this.title,
    required this.description,
    required this.time,
    required this.isActive,
    required this.onStart,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF121818),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? const Color(0xFF00D1FF) : Colors.white10,
          width: 1,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: const Color(0xFF00D1FF).withValues(alpha: 0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title.toUpperCase(),
                style: TextStyle(
                  color: isActive ? const Color(0xFF00D1FF) : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 1.2,
                ),
              ),
              if (isActive)
                Text(
                  time,
                  style: const TextStyle(
                    color: Color(0xFFB44BFF),
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Courier',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isActive ? onComplete : onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive
                    ? const Color(0xFFFF4B6B)
                    : const Color(0xFF1A1F1F),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: isActive ? Colors.transparent : Colors.white10,
                  ),
                ),
              ),
              child: Text(
                isActive ? 'COMPLETE QUEST' : 'START QUEST',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
