import 'position.dart';

enum GhostType { boo, goomba, koopa, shyguy }

enum Direction { up, down, left, right, none }

class Ghost {
  Position position;
  final GhostType type;
  bool isScared;
  Direction currentDirection;

  Ghost({
    required this.position,
    required this.type,
    this.isScared = false,
    this.currentDirection = Direction.right,
  });

  Ghost copyWith({
    Position? position,
    GhostType? type,
    bool? isScared,
    Direction? currentDirection,
  }) {
    return Ghost(
      position: position ?? this.position,
      type: type ?? this.type,
      isScared: isScared ?? this.isScared,
      currentDirection: currentDirection ?? this.currentDirection,
    );
  }
}
