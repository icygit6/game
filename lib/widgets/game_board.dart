import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/ghost.dart';
import '../models/position.dart';

class GameBoard extends StatelessWidget {
  final List<List<int>> board;
  final Position marioPosition;
  final List<Ghost> ghosts;
  final ValueChanged<Direction> onSwipe;

  const GameBoard({
    super.key,
    required this.board,
    required this.marioPosition,
    required this.ghosts,
    required this.onSwipe,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity == null) return;
        if (details.primaryVelocity! < 0) {
          onSwipe(Direction.up);
        } else if (details.primaryVelocity! > 0) {
          onSwipe(Direction.down);
        }
      },
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity == null) return;
        if (details.primaryVelocity! < 0) {
          onSwipe(Direction.left);
        } else if (details.primaryVelocity! > 0) {
          onSwipe(Direction.right);
        }
      },
      child: Container(
        color: Colors.black,
        child: Center(
          child: AspectRatio(
            aspectRatio: GameConstants.gridWidth / GameConstants.gridHeight,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: GameConstants.brickRed, width: 4),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double cellSize =
                      constraints.maxWidth / GameConstants.gridWidth;

                  return Stack(
                    children: [
                      ..._buildBoard(cellSize),
                      ..._buildGhosts(cellSize),
                      _buildMario(cellSize),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBoard(double cellSize) {
    List<Widget> cells = [];

    for (int y = 0; y < board.length; y++) {
      for (int x = 0; x < board[y].length; x++) {
        cells.add(
          Positioned(
            left: x * cellSize,
            top: y * cellSize,
            child: Container(
              width: cellSize,
              height: cellSize,
              decoration: BoxDecoration(
                color: _getCellColor(board[y][x]),
                border: board[y][x] == 1
                    ? Border.all(color: const Color(0xFF6B4423), width: 0.5)
                    : null,
              ),
              child: _getCellContent(board[y][x], cellSize),
            ),
          ),
        );
      }
    }

    return cells;
  }

  Color _getCellColor(int cellValue) {
    switch (cellValue) {
      case 1:
        return GameConstants.wallBrown;
      default:
        return Colors.black;
    }
  }

  Widget? _getCellContent(int cellValue, double cellSize) {
    switch (cellValue) {
      case 2:
        return Center(
          child: Container(
            width: cellSize * 0.3,
            height: cellSize * 0.3,
            decoration: const BoxDecoration(
              color: GameConstants.coinYellow,
              shape: BoxShape.circle,
            ),
          ),
        );
      case 3:
        return Center(
          child: Text('⭐', style: TextStyle(fontSize: cellSize * 0.6)),
        );
      default:
        return null;
    }
  }

  Widget _buildMario(double cellSize) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 150),
      left: marioPosition.x * cellSize,
      top: marioPosition.y * cellSize,
      child: SizedBox(
        width: cellSize,
        height: cellSize,
        child: Center(
          child: Text('🍄', style: TextStyle(fontSize: cellSize * 0.8)),
        ),
      ),
    );
  }

  List<Widget> _buildGhosts(double cellSize) {
    return ghosts.map((ghost) {
      return AnimatedPositioned(
        duration: const Duration(milliseconds: 250),
        left: ghost.position.x * cellSize,
        top: ghost.position.y * cellSize,
        child: SizedBox(
          width: cellSize,
          height: cellSize,
          child: Center(
            child: Text(
              ghost.isScared ? '💙' : _getGhostEmoji(ghost.type),
              style: TextStyle(fontSize: cellSize * 0.7),
            ),
          ),
        ),
      );
    }).toList();
  }

  String _getGhostEmoji(GhostType type) {
    switch (type) {
      case GhostType.boo:
        return '👻';
      case GhostType.goomba:
        return '🟤';
      case GhostType.koopa:
        return '🐢';
      case GhostType.shyguy:
        return '😷';
    }
  }
}
