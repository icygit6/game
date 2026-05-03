import 'package:flutter/material.dart';

class MarioHud extends StatelessWidget {
  final int score;
  final int lives;
  final int powerSeconds;
  final bool isPaused;
  final bool isReady;
  final VoidCallback onPlay;
  final VoidCallback onTogglePause;
  final VoidCallback onReset;

  const MarioHud({
    super.key,
    required this.score,
    required this.lives,
    required this.powerSeconds,
    required this.isPaused,
    required this.isReady,
    required this.onPlay,
    required this.onTogglePause,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0F1116),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStat('SCORE', score),
          _buildStat('LIVES', lives),
          if (powerSeconds > 0) _buildStat('STAR', powerSeconds),
          if (isReady)
            TextButton(onPressed: onPlay, child: const Text('PLAY'))
          else
            IconButton(
              onPressed: onTogglePause,
              icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
              color: Colors.white,
            ),
          TextButton(onPressed: onReset, child: const Text('RESET')),
        ],
      ),
    );
  }

  Widget _buildStat(String label, int value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
        Text(
          value.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
