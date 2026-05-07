import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../constants.dart';
import '../maze_generator.dart';
import '../models/ghost.dart';
import '../models/position.dart';
import '../widgets/game_board.dart';
import '../widgets/game_hud.dart';
import 'game_over_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  static final _rng = Random();

  // ── Game state ──────────────────────────────────────────────────────────────
  late List<List<int>> _board;
  late Position _marioPos;
  late List<Ghost> _ghosts;
  late Position _playerRespawn;
  late List<Position> _ghostRespawns;

  Direction _dir = Direction.none;
  Direction _nextDir = Direction.none;

  int _score = 0;
  int _lives = GameConstants.initialLives;
  int _time = GameConstants.gameTimerDuration.inSeconds;
  bool _powered = false;
  bool _gameOver = false;
  bool _isWin = false;
  int _boardVersion = 0;
  int _ghostTick = 0;
  bool _navigating = false;

  int _level = 1;
  bool _paused = false;
  bool _invincible = false;
  bool _invincibleFlash = true;
  int _ghostChain = 0;
  bool _levelClearing = false;

  // ── Death animation state ──────────────────────────────────────────────────
  bool _isDying = false;
  late AnimationController _deathController;
  late Animation<double> _deathProgress;

  // ── Audio ──────────────────────────────────────────────────────────────────
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  // ── Focus node for keyboard input ──────────────────────────────────────────
  late FocusNode _focusNode;

  // ── Timers ─────────────────────────────────────────────────────────────────
  Timer? _mainTimer;
  Timer? _countTimer;
  Timer? _powerTimer;
  Timer? _invincibleTimer;
  Timer? _levelClearTimer;

  // ── Lifecycle ──────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();

    _deathController = AnimationController(
      duration: const Duration(milliseconds: 1100),
      vsync: this,
    );
    _deathProgress = CurvedAnimation(
      parent: _deathController,
      curve: Curves.easeIn,
    );
    _deathController.addListener(() => setState(() {}));
    _deathController.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finishDeath();
    });

    _initGame();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _deathController.dispose();
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
    _cancelTimers();
    super.dispose();
  }

  // ── Audio Handlers ─────────────────────────────────────────────────────────
  void _playBgm() async {
    await _bgmPlayer.setReleaseMode(ReleaseMode.stop);
    await _bgmPlayer.play(AssetSource('pacman_beginning.wav'));
  }

  void _playSound(String assetName) async {
    await _sfxPlayer.play(AssetSource(assetName));
  }

  void _stopBgm() async {
    await _bgmPlayer.stop();
  }

  // ── Initialisation ─────────────────────────────────────────────────────────
  void _initGame() {
    _playBgm();
    final maze = MazeGenerator.generate();
    _board = maze.board;
    _marioPos = maze.playerStart;
    _playerRespawn = maze.playerStart;
    _ghostRespawns = List.from(maze.ghostStarts);

    _ghosts = List.generate(
      maze.ghostStarts.length.clamp(0, 4),
      (i) => Ghost(
        position: maze.ghostStarts[i],
        type: GhostType.values[i % GhostType.values.length],
      ),
    );

    _dir = Direction.none;
    _nextDir = Direction.none;
    _score = 0;
    _lives = GameConstants.initialLives;
    _time = GameConstants.gameTimerDuration.inSeconds;
    _powered = false;
    _gameOver = false;
    _isWin = false;
    _boardVersion = 0;
    _ghostTick = 0;
    _navigating = false;
    _level = 1;
    _paused = false;
    _invincible = false;
    _invincibleFlash = true;
    _ghostChain = 0;
    _levelClearing = false;
    _isDying = false;

    _startTimers();
  }

  void _nextLevel() {
    _levelClearing = false;
    _level++;
    final maze = MazeGenerator.generate();
    _board = maze.board;
    _marioPos = maze.playerStart;
    _playerRespawn = maze.playerStart;
    _ghostRespawns = List.from(maze.ghostStarts);

    _ghosts = List.generate(
      maze.ghostStarts.length.clamp(0, 4),
      (i) => Ghost(
        position: maze.ghostStarts[i],
        type: GhostType.values[i % GhostType.values.length],
      ),
    );

    _dir = Direction.none;
    _nextDir = Direction.none;
    _time = GameConstants.gameTimerDuration.inSeconds;
    _powered = false;
    _boardVersion = 0;
    _ghostTick = 0;
    _ghostChain = 0;
    _invincible = false;
    _invincibleFlash = true;
    _isDying = false;

    _startTimers();
    setState(() {});
  }

  void _startTimers() {
    _cancelTimers();
    _mainTimer = Timer.periodic(GameConstants.gameTickDuration, (_) {
      if (_gameOver || _paused || _levelClearing || _isDying) return;
      _tick();
    });
    _countTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_gameOver || _paused || _levelClearing || _isDying) return;
      setState(() {
        _time--;
        if (_time <= 0) _endGame(false);
      });
    });
  }

  void _cancelTimers() {
    _mainTimer?.cancel();
    _countTimer?.cancel();
    _powerTimer?.cancel();
    _invincibleTimer?.cancel();
    _levelClearTimer?.cancel();
    _mainTimer = null;
    _countTimer = null;
    _powerTimer = null;
    _invincibleTimer = null;
    _levelClearTimer = null;
  }

  void _togglePause() {
    if (_gameOver || _levelClearing || _isDying) return;
    setState(() => _paused = !_paused);
    if (!_paused) _focusNode.requestFocus();
  }

  // ── Main game tick ──────────────────────────────────────────────────────────
  void _tick() {
    if (_paused) return; // Pause main frame tick early

    _ghostTick++;
    bool boardChanged = false;

    if (_canMove(_marioPos, _nextDir)) _dir = _nextDir;
    if (_dir != Direction.none && _canMove(_marioPos, _dir)) {
      _marioPos = _step(_marioPos, _dir);
      final cell = _board[_marioPos.y][_marioPos.x];
      if (cell == 2) {
        _score += GameConstants.pointsPerCoin;
        _board[_marioPos.y][_marioPos.x] = 0;
        _playSound('pacman_chomp.wav');
        boardChanged = true;
      } else if (cell == 3) {
        _score += GameConstants.pointsPerStar;
        _board[_marioPos.y][_marioPos.x] = 0;
        _playSound('pacman_chomp.wav');
        boardChanged = true;
        _activatePower();
      }
    }

    final ghostInterval = (GameConstants.ghostTickInterval - (_level - 1))
        .clamp(1, GameConstants.ghostTickInterval);
    if (_ghostTick % ghostInterval == 0) _moveGhosts();

    if (_invincible) _invincibleFlash = !_invincibleFlash;

    _checkCollisions();
    if (!_gameOver && !_levelClearing) _checkWin();

    if (boardChanged) _boardVersion++;
    setState(() {});
  }

  // ── Movement helpers ────────────────────────────────────────────────────────
  bool _canMove(Position pos, Direction dir) {
    if (dir == Direction.none) return false;
    final np = _step(pos, dir);
    if (np.x < 0 ||
        np.x >= GameConstants.gridWidth ||
        np.y < 0 ||
        np.y >= GameConstants.gridHeight) {
      return false;
    }
    return _board[np.y][np.x] != 1;
  }

  Position _step(Position pos, Direction dir) => switch (dir) {
    Direction.up => Position(pos.x, pos.y - 1),
    Direction.down => Position(pos.x, pos.y + 1),
    Direction.left => Position(pos.x - 1, pos.y),
    Direction.right => Position(pos.x + 1, pos.y),
    Direction.none => pos,
  };

  List<Direction> _validDirs(Position pos) => [
    Direction.up,
    Direction.down,
    Direction.left,
    Direction.right,
  ].where((d) => _canMove(pos, d)).toList();

  // ── Ghost AI ─────────────────────────────────────────────────────────────────
  void _moveGhosts() {
    final chaseMap = _computeDistanceMapFrom(_marioPos);
    final ambushMap = _computeAmbushMap();

    for (int i = 0; i < _ghosts.length; i++) {
      final ghost = _ghosts[i];
      final options = _validDirs(ghost.position);
      if (options.isEmpty) continue;

      final noReverse = options
          .where((d) => d != _opposite(ghost.currentDirection))
          .toList();
      final candidates = noReverse.isNotEmpty ? noReverse : options;

      final chosen = _powered
          ? _fleeDir(ghost.position, candidates, chaseMap)
          : _pickGhostDir(ghost, candidates, chaseMap, ambushMap);

      _ghosts[i] = ghost.copyWith(
        position: _step(ghost.position, chosen),
        currentDirection: chosen,
      );
    }
  }

  Direction _pickGhostDir(
    Ghost ghost,
    List<Direction> candidates,
    List<List<int>> chaseMap,
    List<List<int>> ambushMap,
  ) {
    switch (ghost.type) {
      case GhostType.boo:
        return _chaseDir(
          ghost.position,
          candidates,
          chaseMap,
          randomChance: 0.10,
        );
      case GhostType.goomba:
        return _chaseDir(
          ghost.position,
          candidates,
          ambushMap,
          randomChance: 0.15,
        );
      case GhostType.koopa:
        if (_rng.nextDouble() < 0.65) {
          return candidates[_rng.nextInt(candidates.length)];
        }
        return _chaseDir(
          ghost.position,
          candidates,
          chaseMap,
          randomChance: 0.0,
        );
      case GhostType.shyguy:
        final dist = chaseMap[ghost.position.y][ghost.position.x];
        if (dist <= 3) {
          return _fleeDir(ghost.position, candidates, chaseMap);
        }
        return _chaseDir(
          ghost.position,
          candidates,
          chaseMap,
          randomChance: 0.30,
        );
    }
  }

  List<List<int>> _computeDistanceMapFrom(Position origin) {
    final w = GameConstants.gridWidth;
    final h = GameConstants.gridHeight;
    final dist = List.generate(h, (_) => List.filled(w, 9999));
    final queue = <Position>[origin];
    dist[origin.y][origin.x] = 0;

    int head = 0;
    while (head < queue.length) {
      final curr = queue[head++];
      final currDist = dist[curr.y][curr.x];
      for (final dir in [
        Direction.up,
        Direction.down,
        Direction.left,
        Direction.right,
      ]) {
        final next = _step(curr, dir);
        if (next.x >= 0 &&
            next.x < w &&
            next.y >= 0 &&
            next.y < h &&
            _board[next.y][next.x] != 1 &&
            dist[next.y][next.x] > currDist + 1) {
          dist[next.y][next.x] = currDist + 1;
          queue.add(next);
        }
      }
    }
    return dist;
  }

  List<List<int>> _computeAmbushMap() {
    var target = _marioPos;
    final moveDir = _dir == Direction.none ? Direction.right : _dir;
    for (int i = 0; i < 4; i++) {
      final next = _step(target, moveDir);
      if (next.x >= 0 &&
          next.x < GameConstants.gridWidth &&
          next.y >= 0 &&
          next.y < GameConstants.gridHeight &&
          _board[next.y][next.x] != 1) {
        target = next;
      }
    }
    return _computeDistanceMapFrom(target);
  }

  Direction _opposite(Direction d) => switch (d) {
    Direction.up => Direction.down,
    Direction.down => Direction.up,
    Direction.left => Direction.right,
    Direction.right => Direction.left,
    Direction.none => Direction.none,
  };

  Direction _chaseDir(
    Position from,
    List<Direction> options,
    List<List<int>> distMap, {
    double randomChance = 0.0,
  }) {
    if (options.length > 1 && _rng.nextDouble() < randomChance) {
      return options[_rng.nextInt(options.length)];
    }
    return options.reduce((best, d) {
      final nd = distMap[_step(from, d).y][_step(from, d).x];
      final bd = distMap[_step(from, best).y][_step(from, best).x];
      return nd < bd ? d : best;
    });
  }

  Direction _fleeDir(
    Position from,
    List<Direction> options,
    List<List<int>> distMap,
  ) {
    return options.reduce((best, d) {
      final nd = distMap[_step(from, d).y][_step(from, d).x];
      final bd = distMap[_step(from, best).y][_step(from, best).x];
      return nd > bd ? d : best;
    });
  }

  // ── Power-up ────────────────────────────────────────────────────────────────
  void _activatePower() {
    _powerTimer?.cancel();
    _powered = true;
    _ghostChain = 0;
    for (int i = 0; i < _ghosts.length; i++) {
      _ghosts[i] = _ghosts[i].copyWith(isScared: true);
    }
    _powerTimer = Timer(GameConstants.powerUpDuration, () {
      if (!mounted) return;
      setState(() {
        _powered = false;
        _ghostChain = 0;
        for (int i = 0; i < _ghosts.length; i++) {
          _ghosts[i] = _ghosts[i].copyWith(isScared: false);
        }
      });
    });
  }

  // ── Collision & win/lose ────────────────────────────────────────────────────
  void _checkCollisions() {
    if (_invincible || _isDying) return;
    for (int i = 0; i < _ghosts.length; i++) {
      if (_ghosts[i].position != _marioPos) continue;
      if (_powered) {
        _ghostChain++;
        final multiplier = 1 << (_ghostChain - 1).clamp(0, 3);
        _score += GameConstants.pointsPerGhost * multiplier;
        final respawn = i < _ghostRespawns.length
            ? _ghostRespawns[i]
            : _ghostRespawns.first;
        _ghosts[i] = _ghosts[i].copyWith(position: respawn, isScared: false);
      } else {
        _loseLife();
        return;
      }
    }
  }

  void _loseLife() {
    _lives--;
    _isDying = true;
    _dir = Direction.none;
    _nextDir = Direction.none;
    _powerTimer?.cancel();
    _powered = false;
    _ghostChain = 0;

    // Play death animation
    _playSound('pacman_death.wav');
    _deathController.forward(from: 0.0);

    if (_lives <= 0) {
      // After animation, trigger game over
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) _endGame(false);
      });
      return;
    }
  }

  void _finishDeath() {
    if (!mounted || _lives <= 0) return;

    // Reset positions for next life
    _marioPos = _playerRespawn;
    for (int i = 0; i < _ghosts.length; i++) {
      final respawn = i < _ghostRespawns.length
          ? _ghostRespawns[i]
          : _ghostRespawns.first;
      _ghosts[i] = _ghosts[i].copyWith(position: respawn, isScared: false);
    }

    // Apply 1-second delay before respawning completely
    Timer(const Duration(seconds: 1), () {
      if (!mounted || _gameOver) return;
      setState(() {
        _isDying = false;
        _invincible = true;
        _deathController.reset();
      });
      _invincibleTimer = Timer(GameConstants.invincibilityDuration, () {
        if (!mounted) return;
        setState(() {
          _invincible = false;
          _invincibleFlash = true;
        });
      });
    });
  }

  void _checkWin() {
    for (final row in _board) {
      for (final cell in row) {
        if (cell == 2 || cell == 3) return;
      }
    }
    _levelClearing = true;
    _powerTimer?.cancel();
    setState(() {});
    _levelClearTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      _nextLevel();
    });
  }

  void _endGame(bool win) {
    if (_gameOver || _navigating) return;
    _stopBgm();
    if (!win) _playSound('pacman_death.wav');
    _gameOver = true;
    _isWin = win;
    _cancelTimers();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (!mounted || _navigating) return;
      _navigating = true;
      try {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (ctx) => GameOverScreen(
                score: _score,
                isWin: _isWin,
                onRestart: () {
                  Navigator.pushReplacement(
                    ctx,
                    MaterialPageRoute(builder: (_) => const GameScreen()),
                  );
                },
              ),
            ),
          );
        }
      } catch (e) {
        if (kDebugMode) print('Navigation error: $e');
      }
    });
  }

  // ── Input ───────────────────────────────────────────────────────────────────
  void _onInput(Direction dir) {
    if (_gameOver || _paused || _isDying) return;
    setState(() => _nextDir = dir);
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        _onInput(Direction.up);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowDown:
        _onInput(Direction.down);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft:
        _onInput(Direction.left);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowRight:
        _onInput(Direction.right);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.keyP:
      case LogicalKeyboardKey.escape:
        _togglePause();
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  GameHUD(
                    score: _score,
                    lives: _lives,
                    remainingTime: _time,
                    isPowerUpActive: _powered,
                    level: _level,
                    isPaused: _paused,
                    onSurrender: () => _endGame(false),
                    onPause: _togglePause,
                  ),
                  Expanded(
                    child: GameBoard(
                      board: _board,
                      boardVersion: _boardVersion,
                      marioPosition: _marioPos,
                      ghosts: _ghosts,
                      onSwipe: _onInput,
                      showMario: _isDying || !_invincible || _invincibleFlash,
                      isDying: _isDying,
                      deathProgress: _deathProgress.value,
                    ),
                  ),
                ],
              ),
              if (_paused)
                _buildOverlay(
                  icon: Icons.pause_circle_filled,
                  title: 'PAUSED',
                  subtitle: 'Press P / ESC  or tap  ⏸  to resume',
                ),
              if (_levelClearing)
                _buildOverlay(
                  icon: Icons.star_rounded,
                  title: 'LEVEL $_level CLEAR!',
                  subtitle: 'Preparing Level ${_level + 1}…',
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 64),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white70, fontSize: 15),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
