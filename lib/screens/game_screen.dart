import 'dart:async';
import 'package:flutter/material.dart';
import '../constants.dart';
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

class _GameScreenState extends State<GameScreen> {
  Position _marioPosition = const Position(7, 18);
  Direction _currentDirection = Direction.none;
  Direction _nextDirection = Direction.none;

  List<Ghost> _ghosts = [];
  List<List<int>> _currentBoard = [];

  int _score = 0;
  int _lives = GameConstants.initialLives;
  int _remainingTime = GameConstants.gameTimerDuration.inSeconds;
  bool _isPowerUpActive = false;
  bool _isGameOver = false;
  bool _isWin = false;

  Timer? _gameTimer;
  Timer? _ghostTimer;
  Timer? _countdownTimer;
  Timer? _powerUpTimer;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    _currentBoard = gameBoard.map((row) => List<int>.from(row)).toList();

    _ghosts = [
      Ghost(position: const Position(7, 9), type: GhostType.boo),
      Ghost(position: const Position(6, 9), type: GhostType.goomba),
      Ghost(position: const Position(8, 9), type: GhostType.koopa),
      Ghost(position: const Position(7, 8), type: GhostType.shyguy),
    ];

    _startGameTimers();
  }

  void _startGameTimers() {
    _gameTimer = Timer.periodic(GameConstants.gameTickDuration, (_) {
      _updateGame();
    });

    _ghostTimer = Timer.periodic(GameConstants.ghostTickDuration, (_) {
      _moveGhosts();
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _remainingTime--;
        if (_remainingTime <= 0) {
          _endGame(false);
        }
      });
    });
  }

  void _updateGame() {
    if (_isGameOver) return;

    setState(() {
      _moveMario();
      _checkCollisions();
      _checkWinCondition();
    });
  }

  void _moveMario() {
    if (_canMove(_marioPosition, _nextDirection)) {
      _currentDirection = _nextDirection;
    }

    if (_currentDirection == Direction.none) return;

    Position newPosition = _getNewPosition(_marioPosition, _currentDirection);

    if (_canMove(_marioPosition, _currentDirection)) {
      _marioPosition = newPosition;

      int cellValue = _currentBoard[_marioPosition.y][_marioPosition.x];
      if (cellValue == 2) {
        _score += GameConstants.pointsPerCoin;
        _currentBoard[_marioPosition.y][_marioPosition.x] = 0;
      } else if (cellValue == 3) {
        _score += GameConstants.pointsPerStar;
        _currentBoard[_marioPosition.y][_marioPosition.x] = 0;
        _activatePowerUp();
      }
    }
  }

  void _moveGhosts() {
    if (_isGameOver) return;

    setState(() {
      for (int i = 0; i < _ghosts.length; i++) {
        Ghost ghost = _ghosts[i];

        Direction newDirection;
        if (_isPowerUpActive) {
          newDirection = _getAwayFromMarioDirection(ghost.position);
        } else {
          newDirection = _getTowardMarioDirection(ghost.position);
        }

        Position newPosition = _getNewPosition(ghost.position, newDirection);

        if (_canMove(ghost.position, newDirection)) {
          _ghosts[i] = ghost.copyWith(
            position: newPosition,
            currentDirection: newDirection,
          );
        } else {
          List<Direction> possibleDirections = _getPossibleDirections(
            ghost.position,
          );
          if (possibleDirections.isNotEmpty) {
            possibleDirections.shuffle();
            Direction randomDir = possibleDirections.first;
            newPosition = _getNewPosition(ghost.position, randomDir);
            _ghosts[i] = ghost.copyWith(
              position: newPosition,
              currentDirection: randomDir,
            );
          }
        }
      }

      _checkCollisions();
    });
  }

  Direction _getTowardMarioDirection(Position ghostPos) {
    int dx = _marioPosition.x - ghostPos.x;
    int dy = _marioPosition.y - ghostPos.y;

    List<Direction> options = [];

    if (dx.abs() > dy.abs()) {
      options.add(dx > 0 ? Direction.right : Direction.left);
      options.add(dy > 0 ? Direction.down : Direction.up);
    } else {
      options.add(dy > 0 ? Direction.down : Direction.up);
      options.add(dx > 0 ? Direction.right : Direction.left);
    }

    for (Direction dir in options) {
      if (_canMove(ghostPos, dir)) {
        return dir;
      }
    }

    return Direction.right;
  }

  Direction _getAwayFromMarioDirection(Position ghostPos) {
    int dx = _marioPosition.x - ghostPos.x;
    int dy = _marioPosition.y - ghostPos.y;

    List<Direction> options = [];

    if (dx.abs() > dy.abs()) {
      options.add(dx < 0 ? Direction.right : Direction.left);
      options.add(dy < 0 ? Direction.down : Direction.up);
    } else {
      options.add(dy < 0 ? Direction.down : Direction.up);
      options.add(dx < 0 ? Direction.right : Direction.left);
    }

    for (Direction dir in options) {
      if (_canMove(ghostPos, dir)) {
        return dir;
      }
    }

    return Direction.right;
  }

  List<Direction> _getPossibleDirections(Position pos) {
    List<Direction> directions = [];
    for (Direction dir in Direction.values) {
      if (dir != Direction.none && _canMove(pos, dir)) {
        directions.add(dir);
      }
    }
    return directions;
  }

  Position _getNewPosition(Position pos, Direction dir) {
    switch (dir) {
      case Direction.up:
        return Position(pos.x, pos.y - 1);
      case Direction.down:
        return Position(pos.x, pos.y + 1);
      case Direction.left:
        return Position(pos.x - 1, pos.y);
      case Direction.right:
        return Position(pos.x + 1, pos.y);
      case Direction.none:
        return pos;
    }
  }

  bool _canMove(Position pos, Direction dir) {
    Position newPos = _getNewPosition(pos, dir);

    if (newPos.y < 0 ||
        newPos.y >= GameConstants.gridHeight ||
        newPos.x < 0 ||
        newPos.x >= GameConstants.gridWidth) {
      return false;
    }

    return _currentBoard[newPos.y][newPos.x] != 1;
  }

  void _activatePowerUp() {
    setState(() {
      _isPowerUpActive = true;
      for (int i = 0; i < _ghosts.length; i++) {
        _ghosts[i] = _ghosts[i].copyWith(isScared: true);
      }
    });

    _powerUpTimer?.cancel();
    _powerUpTimer = Timer(GameConstants.powerUpDuration, () {
      setState(() {
        _isPowerUpActive = false;
        for (int i = 0; i < _ghosts.length; i++) {
          _ghosts[i] = _ghosts[i].copyWith(isScared: false);
        }
      });
    });
  }

  void _checkCollisions() {
    for (int i = 0; i < _ghosts.length; i++) {
      if (_ghosts[i].position == _marioPosition) {
        if (_isPowerUpActive) {
          setState(() {
            _score += GameConstants.pointsPerGhost;
            _ghosts[i] = _ghosts[i].copyWith(
              position: const Position(7, 9),
              isScared: false,
            );
          });
        } else {
          _loseLife();
        }
      }
    }
  }

  void _loseLife() {
    setState(() {
      _lives--;
      if (_lives <= 0) {
        _endGame(false);
      } else {
        _marioPosition = const Position(7, 18);
        _currentDirection = Direction.none;
        _nextDirection = Direction.none;
      }
    });
  }

  void _checkWinCondition() {
    bool hasCoinsOrStars = false;
    for (List<int> row in _currentBoard) {
      for (int cell in row) {
        if (cell == 2 || cell == 3) {
          hasCoinsOrStars = true;
          break;
        }
      }
      if (hasCoinsOrStars) break;
    }

    if (!hasCoinsOrStars) {
      _endGame(true);
    }
  }

  void _endGame(bool isWin) {
    setState(() {
      _isGameOver = true;
      _isWin = isWin;
    });

    _gameTimer?.cancel();
    _ghostTimer?.cancel();
    _countdownTimer?.cancel();
    _powerUpTimer?.cancel();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => GameOverScreen(
              score: _score,
              isWin: _isWin,
              onRestart: _handleRestart,
            ),
          ),
        );
      }
    });
  }

  void _handleRestart() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const GameScreen()),
    );
  }

  void _handleSwipe(Direction direction) {
    setState(() {
      _nextDirection = direction;
    });
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _ghostTimer?.cancel();
    _countdownTimer?.cancel();
    _powerUpTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            GameHUD(
              score: _score,
              lives: _lives,
              remainingTime: _remainingTime,
              isPowerUpActive: _isPowerUpActive,
            ),
            Expanded(
              child: GameBoard(
                board: _currentBoard,
                marioPosition: _marioPosition,
                ghosts: _ghosts,
                onSwipe: _handleSwipe,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
