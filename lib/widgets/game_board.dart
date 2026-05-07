import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants.dart';
import '../models/ghost.dart';
import '../models/position.dart';

// ── Board painter (walls, coins, stars) ──────────────────────────────────────
// Only repaints when boardVersion changes — massive perf win vs Widget rebuilds.
class _BoardPainter extends CustomPainter {
  final List<List<int>> board;
  final int version;
  final double cellW;
  final double cellH;

  _BoardPainter({
    required this.board,
    required this.version,
    required this.cellW,
    required this.cellH,
  });

  static final _wallFill = Paint()..color = GameConstants.wallDark;
  static final _wallBorder = Paint()
    ..color = GameConstants.wallLight
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;
  static final _coinFill = Paint()..color = GameConstants.coinYellow;
  static final _starFill = Paint()
    ..color = GameConstants.starOrange
    ..style = PaintingStyle.fill;
  static final _bg = Paint()..color = Colors.black;
  static final _coinGlow = Paint()
    ..color = const Color(0x44FFD700)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
  static final _starGlow = Paint()
    ..color = const Color(0x66FFA500)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
  static final _starShimmer = Paint()..color = Colors.white70;

  @override
  void paint(Canvas canvas, Size size) {
    // Background
    canvas.drawRect(Offset.zero & size, _bg);

    for (int y = 0; y < board.length; y++) {
      final row = board[y];
      for (int x = 0; x < row.length; x++) {
        final cell = row[x];
        if (cell == 0) continue;

        final left = x * cellW;
        final top = y * cellH;
        final rect = Rect.fromLTWH(left, top, cellW, cellH);
        final cx = left + cellW * 0.5;
        final cy = top + cellH * 0.5;

        switch (cell) {
          case 1: // Wall — rounded rect with border for depth
            final rr = RRect.fromRectAndRadius(rect, const Radius.circular(2));
            canvas.drawRRect(rr, _wallFill);
            canvas.drawRRect(rr, _wallBorder);

          case 2: // Coin — dot with soft glow
            final r = cellW * 0.18;
            canvas.drawCircle(Offset(cx, cy), r + 2, _coinGlow);
            canvas.drawCircle(Offset(cx, cy), r, _coinFill);

          case 3: // Power star
            _drawStar(canvas, Offset(cx, cy), cellW * 0.38);
        }
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius) {
    const int pts = 5;
    final inner = radius * 0.42;
    final path = Path();
    for (int i = 0; i < pts * 2; i++) {
      final angle = (i * math.pi / pts) - math.pi / 2;
      final r = i.isEven ? radius : inner;
      final px = center.dx + r * math.cos(angle);
      final py = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    path.close();
    // Draw glow, fill, and shimmer using cached paints
    canvas.drawPath(path, _starGlow);
    canvas.drawPath(path, _starFill);
    canvas.drawCircle(center, radius * 0.16, _starShimmer);
  }

  @override
  bool shouldRepaint(_BoardPainter old) => version != old.version;
}

// ── Ghost image widget ────────────────────────────────────────────────────────
class _GhostWidget extends StatelessWidget {
  final Ghost ghost;
  final double size;

  const _GhostWidget({required this.ghost, required this.size});

  // Image paths for each ghost type (stored in lib/images)
  static const _imageMap = {
    GhostType.boo: 'lib/images/boo.png',
    GhostType.goomba: 'lib/images/goomba.png',
    GhostType.koopa: 'lib/images/koopa.png',
    GhostType.shyguy: 'lib/images/shyguy.png',
  };

  @override
  Widget build(BuildContext context) {
    if (ghost.isScared) {
      return _buildAssetImage('lib/images/ghost_scared.png');
    }
    return _buildAssetImage(_imageMap[ghost.type]!);
  }

  Widget _buildAssetImage(String path) {
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }
}

// ── GameBoard ─────────────────────────────────────────────────────────────────
class GameBoard extends StatelessWidget {
  final List<List<int>> board;
  final int boardVersion;
  final Position marioPosition;
  final List<Ghost> ghosts;
  final ValueChanged<Direction> onSwipe;
  final bool showMario;
  final bool isDying;
  final double deathProgress; // 0.0 → 1.0 driven by AnimationController

  const GameBoard({
    super.key,
    required this.board,
    required this.boardVersion,
    required this.marioPosition,
    required this.ghosts,
    required this.onSwipe,
    this.showMario = true,
    this.isDying = false,
    this.deathProgress = 0.0,
  });

  // Velocity threshold for swipe recognition (px/s)
  static const double _minVelocity = 80.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Horizontal and vertical drags are detected separately for reliability
      onHorizontalDragEnd: (d) {
        final v = d.velocity.pixelsPerSecond.dx;
        if (v.abs() >= _minVelocity) {
          onSwipe(v > 0 ? Direction.right : Direction.left);
        }
      },
      onVerticalDragEnd: (d) {
        final v = d.velocity.pixelsPerSecond.dy;
        if (v.abs() >= _minVelocity) {
          onSwipe(v > 0 ? Direction.down : Direction.up);
        }
      },
      child: Container(
        color: Colors.black,
        child: Center(
          child: AspectRatio(
            aspectRatio: GameConstants.gridWidth / GameConstants.gridHeight,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: GameConstants.wallLight, width: 3),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cellW = constraints.maxWidth / GameConstants.gridWidth;
                  final cellH =
                      constraints.maxHeight / GameConstants.gridHeight;

                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      // ── Static board layer — only redraws on coin/star change
                      RepaintBoundary(
                        child: CustomPaint(
                          painter: _BoardPainter(
                            board: board,
                            version: boardVersion,
                            cellW: cellW,
                            cellH: cellH,
                          ),
                          size: Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          ),
                        ),
                      ),

                      // ── Ghost layer
                      for (final g in ghosts)
                        Positioned(
                          left: g.position.x * cellW,
                          top: g.position.y * cellH,
                          width: cellW,
                          height: cellH,
                          child: _GhostWidget(ghost: g, size: cellW),
                        ),

                      // ── Mario layer
                      if (isDying)
                        Positioned(
                          left: marioPosition.x * cellW,
                          top: marioPosition.y * cellH,
                          width: cellW,
                          height: cellH,
                          child: _buildDyingMario(cellW),
                        )
                      else if (showMario)
                        Positioned(
                          left: marioPosition.x * cellW,
                          top: marioPosition.y * cellH,
                          width: cellW,
                          height: cellH,
                          child: _buildMario(cellW),
                        ),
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

  Widget _buildMario(double size) {
    return Image.asset(
      'lib/images/mario.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }

  // Death animation: spin 2 full rotations, shrink to nothing, fade to red
  Widget _buildDyingMario(double size) {
    final spin = deathProgress * 2 * math.pi * 2; // 2 full rotations
    final scale = (1.0 - deathProgress).clamp(0.0, 1.0);
    final redOpacity = (deathProgress * 0.85).clamp(0.0, 1.0);

    return Transform.rotate(
      angle: spin,
      child: Transform.scale(
        scale: scale,
        child: ColorFiltered(
          colorFilter: ColorFilter.matrix(<double>[
            // Blend towards red as progress increases
            1, 0, 0, 0, redOpacity * 180,
            0, 1 - redOpacity * 0.8, 0, 0, 0,
            0, 0, 1 - redOpacity * 0.8, 0, 0,
            0, 0, 0, 1, 0,
          ]),
          child: Image.asset(
            'lib/images/mario.png',
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}
