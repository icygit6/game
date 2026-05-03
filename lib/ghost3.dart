import 'package:flutter/material.dart';

class MyGhost3 extends StatelessWidget {
  final bool isFrightened;

  const MyGhost3({super.key, this.isFrightened = false});

  @override
  Widget build(BuildContext context) {
    final Color bodyColor = isFrightened
        ? const Color(0xFF5C6BC0)
        : const Color(0xFFBDBDBD);

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Container(
        decoration: BoxDecoration(
          color: bodyColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.black54),
        ),
        child: const Center(
          child: Text(
            'B',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
