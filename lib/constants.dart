import 'package:flutter/material.dart';

/// Core game configuration constants — all final to ensure compile-time optimization.
class GameConstants {
  // Prevent instantiation
  GameConstants._();

  // Grid dimensions
  static const int gridWidth = 15;
  static const int gridHeight = 20;

  // Scoring
  static const int initialLives = 3;
  static const int pointsPerCoin = 10;
  static const int pointsPerStar = 50;
  static const int pointsPerGhost = 200;

  // Timing
  static const Duration gameTickDuration = Duration(milliseconds: 150);
  static const Duration powerUpDuration = Duration(seconds: 8);
  static const Duration gameTimerDuration = Duration(seconds: 180);

  // Ghost moves every N game ticks (lower = faster; decreases by 1 per level)
  static const int ghostTickInterval = 2;

  // Invincibility after losing a life
  static const Duration invincibilityDuration = Duration(milliseconds: 2000);

  // Colors
  static const Color marioRed = Color(0xFFE52521);
  static const Color marioBlue = Color(0xFF5C94FC);
  static const Color coinYellow = Color(0xFFFFD700);
  static const Color starOrange = Color(0xFFFFA500);
  static const Color wallDark = Color(0xFF1A3666);
  static const Color wallLight = Color(0xFF2952A3);
  static const Color brickRed = Color(0xFFB8312F);
  static const Color hudBg = Color(0xFF0F1116);
}
