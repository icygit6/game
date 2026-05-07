import 'dart:math';
import 'constants.dart';
import 'models/position.dart';

class MazeResult {
  final List<List<int>> board;
  final Position playerStart;
  final List<Position> ghostStarts;

  const MazeResult({
    required this.board,
    required this.playerStart,
    required this.ghostStarts,
  });
}

class MazeGenerator {
  static final Random _rng = Random();
  // Cache direction vectors for maze carving
  static const List<(int, int)> _directions = [
    (0, -2),
    (0, 2),
    (-2, 0),
    (2, 0),
  ];

  static MazeResult generate() {
    final board = _buildMaze();
    final player = _findBestStart(
      board,
      GameConstants.gridWidth ~/ 2,
      GameConstants.gridHeight - 2,
      searchDown: true,
    );
    final ghosts = _findGhostStarts(board, player);
    _placeStars(board);

    // Clear entity start cells (no coin on spawn)
    board[player.y][player.x] = 0;
    for (final g in ghosts) {
      if (g.y >= 0 &&
          g.y < GameConstants.gridHeight &&
          g.x >= 0 &&
          g.x < GameConstants.gridWidth) {
        board[g.y][g.x] = 0;
      }
    }
    return MazeResult(board: board, playerStart: player, ghostStarts: ghosts);
  }

  // ── Maze carving ──────────────────────────────────────────────────────────
  static List<List<int>> _buildMaze() {
    final w = GameConstants.gridWidth;
    final h = GameConstants.gridHeight;
    // Start all walls
    final grid = List.generate(h, (_) => List.filled(w, 1));

    // Recursive backtracking from top-left inner cell
    _carve(grid, 1, 1, w, h);

    // Remove dead ends to create loops (Pac-Man style)
    _removeDeadEnds(grid, w, h);

    // Keep border solid
    for (int x = 0; x < w; x++) {
      grid[0][x] = 1;
      grid[h - 1][x] = 1;
    }
    for (int y = 0; y < h; y++) {
      grid[y][0] = 1;
      grid[y][w - 1] = 1;
    }

    // Mark open cells as coins (value 2)
    for (int y = 1; y < h - 1; y++) {
      for (int x = 1; x < w - 1; x++) {
        if (grid[y][x] == 0) grid[y][x] = 2;
      }
    }
    return grid;
  }

  static void _carve(List<List<int>> g, int cx, int cy, int w, int h) {
    g[cy][cx] = 0;
    // Shuffle cached directions to randomize maze layout
    final dirs = List<(int, int)>.from(_directions)..shuffle(_rng);
    for (final (dx, dy) in dirs) {
      final nx = cx + dx;
      final ny = cy + dy;
      // nx/ny must be room-cell positions inside border
      if (nx >= 1 && nx <= w - 2 && ny >= 1 && ny <= h - 2 && g[ny][nx] == 1) {
        // Knock down the wall between current and neighbour
        g[cy + dy ~/ 2][cx + dx ~/ 2] = 0;
        _carve(g, nx, ny, w, h);
      }
    }
  }

  static void _removeDeadEnds(List<List<int>> g, int w, int h) {
    bool done = false;
    while (!done) {
      done = true;
      for (int y = 1; y < h - 1; y++) {
        for (int x = 1; x < w - 1; x++) {
          if (g[y][x] == 0) {
            int walls = 0;
            final neighbors = <(int, int)>[];

            if (g[y - 1][x] == 1) {
              walls++;
              neighbors.add((0, -1));
            }
            if (g[y + 1][x] == 1) {
              walls++;
              neighbors.add((0, 1));
            }
            if (g[y][x - 1] == 1) {
              walls++;
              neighbors.add((-1, 0));
            }
            if (g[y][x + 1] == 1) {
              walls++;
              neighbors.add((1, 0));
            }

            // If it's a dead end (3 or 4 walls around it)
            if (walls >= 3) {
              // Try to find a wall we can remove that isn't the outer border
              neighbors.shuffle(_rng);
              for (final (dx, dy) in neighbors) {
                int nx = x + dx;
                int ny = y + dy;
                // Leave outer boundary intact
                if (nx > 0 && nx < w - 1 && ny > 0 && ny < h - 1) {
                  g[ny][nx] = 0; // Knock down wall
                  done = false;
                  break;
                }
              }
            }
          }
        }
      }
    }
  }

  // ── Position helpers ──────────────────────────────────────────────────────
  static Position _findBestStart(
    List<List<int>> board,
    int prefX,
    int prefY, {
    bool searchDown = false,
  }) {
    final w = GameConstants.gridWidth;
    final h = GameConstants.gridHeight;
    final ys = searchDown
        ? List.generate(prefY, (i) => prefY - i) // descend from prefY
        : List.generate(h - 2, (i) => i + 1);

    for (final y in ys) {
      for (int r = 0; r < w; r++) {
        if (prefX - r >= 1 && board[y][prefX - r] == 2) {
          return Position(prefX - r, y);
        }
        if (prefX + r <= w - 2 && board[y][prefX + r] == 2) {
          return Position(prefX + r, y);
        }
      }
    }
    return Position(1, 1);
  }

  static List<Position> _findGhostStarts(
    List<List<int>> board,
    Position playerStart,
  ) {
    final cx = GameConstants.gridWidth ~/ 2;
    final cy = GameConstants.gridHeight ~/ 2;
    final result = <Position>[];
    final seen = <int>{};

    // Spiral outward from centre
    for (int r = 0; result.length < 4 && r <= 10; r++) {
      for (int y = cy - r; y <= cy + r && result.length < 4; y++) {
        for (int x = cx - r; x <= cx + r && result.length < 4; x++) {
          if ((y - cy).abs() != r && (x - cx).abs() != r) continue;
          final key = (y * GameConstants.gridWidth) + x;
          if (!seen.add(key)) continue;
          if (x < 1 || x > GameConstants.gridWidth - 2) continue;
          if (y < 1 || y > GameConstants.gridHeight - 2) continue;
          if (board[y][x] != 2) continue;
          if (x == playerStart.x && y == playerStart.y) continue;
          result.add(Position(x, y));
        }
      }
    }
    return result;
  }

  static void _placeStars(List<List<int>> board) {
    final w = GameConstants.gridWidth;
    final h = GameConstants.gridHeight;
    final halfW = w ~/ 2;
    final halfH = h ~/ 2;

    // Collect coin cells per quadrant
    final quads = [<Position>[], <Position>[], <Position>[], <Position>[]];
    for (int y = 1; y < h - 1; y++) {
      for (int x = 1; x < w - 1; x++) {
        if (board[y][x] == 2) {
          final q = (x >= halfW ? 1 : 0) + (y >= halfH ? 2 : 0);
          quads[q].add(Position(x, y));
        }
      }
    }

    for (final q in quads) {
      if (q.isEmpty) continue;
      final pos = q[_rng.nextInt(q.length)];
      board[pos.y][pos.x] = 3;
    }
  }
}
