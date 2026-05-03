import 'package:flutter/material.dart';

class GameConstants {
  static const int gridWidth = 15;
  static const int gridHeight = 20;
  static const double cellSize = 20.0;

  static const int initialLives = 3;
  static const int pointsPerCoin = 10;
  static const int pointsPerStar = 50;
  static const int pointsPerGhost = 200;

  static const Duration gameTickDuration = Duration(milliseconds: 200);
  static const Duration ghostTickDuration = Duration(milliseconds: 300);
  static const Duration powerUpDuration = Duration(seconds: 8);
  static const Duration gameTimerDuration = Duration(seconds: 180);

  static const Color marioRed = Color(0xFFE52521);
  static const Color marioBlue = Color(0xFF5C94FC);
  static const Color coinYellow = Color(0xFFFFD700);
  static const Color starGold = Color(0xFFFFA500);
  static const Color wallBrown = Color(0xFF8B4513);
  static const Color brickRed = Color(0xFFB8312F);
}

// Game board layout: 0 = path, 1 = wall, 2 = coin, 3 = power star
final List<List<int>> gameBoard = [
  [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
  [1, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 1],
  [1, 2, 1, 1, 2, 1, 2, 1, 2, 1, 2, 1, 1, 2, 1],
  [1, 3, 1, 1, 2, 1, 2, 2, 2, 1, 2, 1, 1, 3, 1],
  [1, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 1],
  [1, 2, 1, 1, 1, 1, 2, 1, 2, 1, 1, 1, 1, 2, 1],
  [1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1],
  [1, 1, 1, 2, 1, 1, 2, 1, 2, 1, 1, 2, 1, 1, 1],
  [0, 0, 1, 2, 1, 0, 2, 2, 2, 0, 1, 2, 1, 0, 0],
  [1, 1, 1, 2, 1, 1, 1, 0, 1, 1, 1, 2, 1, 1, 1],
  [1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1],
  [1, 2, 1, 1, 2, 1, 1, 1, 1, 1, 2, 1, 1, 2, 1],
  [1, 2, 2, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 2, 1],
  [1, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 1],
  [1, 2, 2, 2, 2, 1, 2, 2, 2, 1, 2, 2, 2, 2, 1],
  [1, 2, 1, 1, 1, 1, 2, 1, 2, 1, 1, 1, 1, 2, 1],
  [1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1],
  [1, 3, 1, 2, 1, 1, 1, 1, 1, 1, 1, 2, 1, 3, 1],
  [1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1],
  [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
];
