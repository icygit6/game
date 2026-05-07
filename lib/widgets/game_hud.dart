import 'package:flutter/material.dart';

class GameHUD extends StatelessWidget {
  final int score;
  final int lives;
  final int remainingTime;
  final bool isPowerUpActive;
  final int level;
  final bool isPaused;
  final VoidCallback onSurrender;
  final VoidCallback onPause;

  const GameHUD({
    super.key,
    required this.score,
    required this.lives,
    required this.remainingTime,
    required this.isPowerUpActive,
    required this.level,
    required this.isPaused,
    required this.onSurrender,
    required this.onPause,
  });

  static const TextStyle _labelStyle = TextStyle(
    color: Colors.white70,
    fontSize: 11,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle _scoreStyle = TextStyle(
    color: Color(0xFFFFD700),
    fontSize: 19,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle _timeStyleNormal = TextStyle(
    color: Colors.white,
    fontSize: 19,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle _timeStyleWarning = TextStyle(
    color: Colors.red,
    fontSize: 19,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle _levelStyle = TextStyle(
    color: Color(0xFF5C94FC),
    fontSize: 19,
    fontWeight: FontWeight.bold,
  );

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF1a1a1a),
        border: Border(bottom: BorderSide(color: Color(0xFFE52521), width: 3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Score
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('SCORE', style: _labelStyle),
              Text('$score', style: _scoreStyle),
            ],
          ),

          // Level
          Column(
            children: [
              const Text('LEVEL', style: _labelStyle),
              Text('$level', style: _levelStyle),
            ],
          ),

          // Time
          Column(
            children: [
              const Text('TIME', style: _labelStyle),
              Text(
                _formatTime(remainingTime),
                style: remainingTime < 30 ? _timeStyleWarning : _timeStyleNormal,
              ),
            ],
          ),

          // Lives + controls
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('LIVES', style: _labelStyle),
              Row(
                children: [
                  ...List.generate(
                    3,
                    (index) => Padding(
                      padding: const EdgeInsets.only(left: 3),
                      child: Opacity(
                        opacity: index < lives ? 1.0 : 0.22,
                        child: const Text('❤️', style: TextStyle(fontSize: 15)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Pause button
                  GestureDetector(
                    onTap: onPause,
                    child: Icon(
                      isPaused ? Icons.play_arrow : Icons.pause,
                      color: Colors.white70,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Surrender button
                  GestureDetector(
                    onTap: onSurrender,
                    child: const Icon(Icons.flag, color: Colors.white70, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
