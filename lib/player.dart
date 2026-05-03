import 'package:flutter/material.dart';

class MyPlayer extends StatelessWidget {
  final bool stepToggle;
  final bool isPowered;

  const MyPlayer({super.key, this.stepToggle = false, this.isPowered = false});

  @override
  Widget build(BuildContext context) {
    final Color bodyColor = stepToggle
        ? const Color(0xFFEF5350)
        : const Color(0xFFE53935);
    final Color ringColor = isPowered ? const Color(0xFFFFD54F) : Colors.white;

    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: Container(
        decoration: BoxDecoration(
          color: bodyColor,
          shape: BoxShape.circle,
          border: Border.all(color: ringColor, width: 2),
        ),
        child: const Center(
          child: Text(
            'M',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
