import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:game/ghost.dart';
import 'package:game/ghost2.dart';
import 'package:game/ghost3.dart';
import 'package:game/mario_hud.dart';
import 'package:game/path.dart';
import 'package:game/pixel.dart';
import 'package:game/player.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const int numberInRow = 11;
  static const int numberOfSquares = numberInRow * 16;

  static const int playerStart = numberInRow * 14 + 1;
  static const int ghostStart = numberInRow * 2 - 2;
  static const int ghost2Start = numberInRow * 9 - 1;
  static const int ghost3Start = numberInRow * 11 - 2;

  static const int pipeA = numberInRow * 8 + 1;
  static const int pipeB = numberInRow * 8 + 9;

  static const List<int> starSpawns = [
    numberInRow * 1 + 1,
    numberInRow * 3 + 9,
    numberInRow * 12 + 1,
    numberInRow * 14 + 9,
  ];

  static const List<int> barriers = [
    0,
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    22,
    33,
    44,
    55,
    66,
    77,
    99,
    110,
    121,
    132,
    143,
    154,
    165,
    166,
    167,
    168,
    169,
    170,
    171,
    172,
    173,
    174,
    175,
    164,
    153,
    142,
    131,
    120,
    109,
    87,
    76,
    65,
    54,
    43,
    32,
    21,
    78,
    79,
    80,
    100,
    101,
    102,
    84,
    85,
    86,
    106,
    107,
    108,
    24,
    35,
    46,
    57,
    30,
    41,
    52,
    63,
    81,
    70,
    59,
    61,
    72,
    83,
    26,
    28,
    37,
    38,
    39,
    123,
    134,
    145,
    129,
    140,
    151,
    103,
    114,
    125,
    105,
    116,
    127,
    147,
    148,
    149,
  ];

  late int player;
  late int ghost;
  late int ghost2;
  late int ghost3;

  List<int> coins = [];
  List<int> stars = [];

  String direction = "right";
  String ghostLast = "left";
  String ghostLast2 = "left";
  String ghostLast3 = "down";

  bool preGame = true;
  bool paused = false;
  bool stepToggle = false;
  bool powerMode = false;
  bool gameOverDialogOpen = false;

  int score = 0;
  int lives = 3;
  int powerSecondsLeft = 0;
  int warpCooldownTicks = 0;

  Timer? gameTimer;
  Timer? ghostTimer;
  Timer? powerTimer;

  final AudioPlayer bgmPlayer = AudioPlayer();
  final AudioPlayer pausePlayer = AudioPlayer();
  final AudioPlayer coinPlayer = AudioPlayer();
  final AudioPlayer hitPlayer = AudioPlayer();
  final AudioPlayer powerPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _resetBoard(resetScore: true, resetLives: true);
  }

  @override
  void dispose() {
    _stopTimers();
    bgmPlayer.dispose();
    pausePlayer.dispose();
    coinPlayer.dispose();
    hitPlayer.dispose();
    powerPlayer.dispose();
    super.dispose();
  }

  void startGame() {
    if (!preGame) return;
    setState(() {
      preGame = false;
      paused = false;
    });
    pausePlayer.stop();
    _playBgm();
    _startTimers();
  }

  void _playBgm() {
    bgmPlayer.setReleaseMode(ReleaseMode.loop);
    bgmPlayer.play(AssetSource('pacman_beginning.wav'));
  }

  void _resetGame() {
    _stopTimers();
    bgmPlayer.stop();
    pausePlayer.stop();
    setState(() {
      preGame = true;
      paused = false;
      _resetBoard(resetScore: true, resetLives: true);
    });
  }

  void _togglePause() {
    if (preGame) return;
    setState(() {
      paused = !paused;
    });
    if (paused) {
      bgmPlayer.pause();
      pausePlayer.setReleaseMode(ReleaseMode.loop);
      pausePlayer.play(AssetSource('pacman_intermission.wav'));
    } else {
      pausePlayer.stop();
      bgmPlayer.resume();
    }
  }

  void _startTimers() {
    _stopTimers();
    gameTimer = Timer.periodic(const Duration(milliseconds: 180), (_) {
      if (paused || preGame) return;
      bool shouldGameOver = false;
      setState(() {
        stepToggle = !stepToggle;
        _movePlayer();
        _handleWarp();
        _collectCoin();
        _collectStar();
        shouldGameOver = _resolveCollision();
      });
      if (shouldGameOver) {
        _triggerGameOver();
      }
    });

    ghostTimer = Timer.periodic(const Duration(milliseconds: 220), (_) {
      if (paused || preGame) return;
      bool shouldGameOver = false;
      setState(() {
        moveGhost();
        moveGhost2();
        moveGhost3();
        shouldGameOver = _resolveCollision();
      });
      if (shouldGameOver) {
        _triggerGameOver();
      }
    });
  }

  void _stopTimers() {
    gameTimer?.cancel();
    ghostTimer?.cancel();
    powerTimer?.cancel();
    gameTimer = null;
    ghostTimer = null;
    powerTimer = null;
  }

  void _resetBoard({required bool resetScore, required bool resetLives}) {
    player = playerStart;
    ghost = ghostStart;
    ghost2 = ghost2Start;
    ghost3 = ghost3Start;
    direction = "right";
    ghostLast = "left";
    ghostLast2 = "left";
    ghostLast3 = "down";
    stepToggle = false;
    powerMode = false;
    powerSecondsLeft = 0;
    warpCooldownTicks = 0;
    stars = List<int>.from(starSpawns);
    _buildCoins();
    if (resetScore) score = 0;
    if (resetLives) lives = 3;
  }

  void _buildCoins() {
    coins = [];
    for (int i = 0; i < numberOfSquares; i++) {
      if (!barriers.contains(i) && i != pipeA && i != pipeB) {
        coins.add(i);
      }
    }
    coins.remove(player);
    coins.remove(ghost);
    coins.remove(ghost2);
    coins.remove(ghost3);
    for (final star in stars) {
      coins.remove(star);
    }
  }

  void _movePlayer() {
    switch (direction) {
      case "left":
        _moveLeft();
        break;
      case "right":
        _moveRight();
        break;
      case "up":
        _moveUp();
        break;
      case "down":
        _moveDown();
        break;
    }
  }

  void _moveLeft() {
    if (!barriers.contains(player - 1)) {
      player--;
    }
  }

  void _moveRight() {
    if (!barriers.contains(player + 1)) {
      player++;
    }
  }

  void _moveUp() {
    if (!barriers.contains(player - numberInRow)) {
      player -= numberInRow;
    }
  }

  void _moveDown() {
    if (!barriers.contains(player + numberInRow)) {
      player += numberInRow;
    }
  }

  void _handleWarp() {
    if (warpCooldownTicks > 0) {
      warpCooldownTicks--;
      return;
    }
    if (player == pipeA) {
      player = pipeB;
      warpCooldownTicks = 2;
    } else if (player == pipeB) {
      player = pipeA;
      warpCooldownTicks = 2;
    }
  }

  void _collectCoin() {
    if (coins.contains(player)) {
      coins.remove(player);
      score++;
      coinPlayer.play(AssetSource('pacman_chomp.wav'));
    }
  }

  void _collectStar() {
    if (stars.contains(player)) {
      stars.remove(player);
      powerPlayer.play(AssetSource('pacman_chomp.wav'));
      _activatePowerMode();
    }
  }

  void _activatePowerMode() {
    powerTimer?.cancel();
    powerMode = true;
    powerSecondsLeft = 8;
    powerTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (paused || preGame) return;
      setState(() {
        powerSecondsLeft--;
        if (powerSecondsLeft <= 0) {
          powerMode = false;
          timer.cancel();
        }
      });
    });
  }

  bool _resolveCollision() {
    if (gameOverDialogOpen) return false;
    final bool hitGhost =
        player == ghost || player == ghost2 || player == ghost3;
    if (!hitGhost) return false;

    if (powerMode) {
      if (player == ghost) ghost = ghostStart;
      if (player == ghost2) ghost2 = ghost2Start;
      if (player == ghost3) ghost3 = ghost3Start;
      score += 10;
      return false;
    }

    lives--;
    hitPlayer.play(AssetSource('pacman_death.wav'));
    if (lives <= 0) {
      return true;
    }
    _resetPositionsAfterHit();
    return false;
  }

  void _resetPositionsAfterHit() {
    player = playerStart;
    ghost = ghostStart;
    ghost2 = ghost2Start;
    ghost3 = ghost3Start;
    direction = "right";
    ghostLast = "left";
    ghostLast2 = "left";
    ghostLast3 = "down";
  }

  void _triggerGameOver() {
    if (gameOverDialogOpen) return;
    gameOverDialogOpen = true;
    _stopTimers();
    bgmPlayer.stop();
    pausePlayer.stop();
    setState(() {
      preGame = true;
      paused = false;
    });
    if (!mounted) return;
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Center(child: Text("Game Over")),
          content: Text("Score: $score"),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  preGame = false;
                  paused = false;
                  _resetBoard(resetScore: true, resetLives: true);
                });
                _playBgm();
                _startTimers();
              },
              child: const Text("Restart"),
            ),
          ],
        );
      },
    ).then((_) {
      gameOverDialogOpen = false;
    });
  }

  void moveGhost() {
    if (paused || preGame) return;
    switch (ghostLast) {
      case "left":
        if (!barriers.contains(ghost - 1)) {
          ghost--;
        } else {
          if (!barriers.contains(ghost + numberInRow)) {
            ghost += numberInRow;
            ghostLast = "down";
          } else if (!barriers.contains(ghost + 1)) {
            ghost++;
            ghostLast = "right";
          } else if (!barriers.contains(ghost - numberInRow)) {
            ghost -= numberInRow;
            ghostLast = "up";
          }
        }
        break;
      case "right":
        if (!barriers.contains(ghost + 1)) {
          ghost++;
        } else {
          if (!barriers.contains(ghost - numberInRow)) {
            ghost -= numberInRow;
            ghostLast = "up";
          } else if (!barriers.contains(ghost + numberInRow)) {
            ghost += numberInRow;
            ghostLast = "down";
          } else if (!barriers.contains(ghost - 1)) {
            ghost--;
            ghostLast = "left";
          }
        }
        break;
      case "up":
        if (!barriers.contains(ghost - numberInRow)) {
          ghost -= numberInRow;
          ghostLast = "up";
        } else {
          if (!barriers.contains(ghost + 1)) {
            ghost++;
            ghostLast = "right";
          } else if (!barriers.contains(ghost - 1)) {
            ghost--;
            ghostLast = "left";
          } else if (!barriers.contains(ghost + numberInRow)) {
            ghost += numberInRow;
            ghostLast = "down";
          }
        }
        break;
      case "down":
        if (!barriers.contains(ghost + numberInRow)) {
          ghost += numberInRow;
          ghostLast = "down";
        } else {
          if (!barriers.contains(ghost - 1)) {
            ghost--;
            ghostLast = "left";
          } else if (!barriers.contains(ghost + 1)) {
            ghost++;
            ghostLast = "right";
          } else if (!barriers.contains(ghost - numberInRow)) {
            ghost -= numberInRow;
            ghostLast = "up";
          }
        }
        break;
    }
  }

  void moveGhost2() {
    if (paused || preGame) return;
    switch (ghostLast2) {
      case "left":
        if (!barriers.contains(ghost2 - 1)) {
          ghost2--;
        } else {
          if (!barriers.contains(ghost2 + numberInRow)) {
            ghost2 += numberInRow;
            ghostLast2 = "down";
          } else if (!barriers.contains(ghost2 + 1)) {
            ghost2++;
            ghostLast2 = "right";
          } else if (!barriers.contains(ghost2 - numberInRow)) {
            ghost2 -= numberInRow;
            ghostLast2 = "up";
          }
        }
        break;
      case "right":
        if (!barriers.contains(ghost2 + 1)) {
          ghost2++;
        } else {
          if (!barriers.contains(ghost2 - numberInRow)) {
            ghost2 -= numberInRow;
            ghostLast2 = "up";
          } else if (!barriers.contains(ghost2 + numberInRow)) {
            ghost2 += numberInRow;
            ghostLast2 = "down";
          } else if (!barriers.contains(ghost2 - 1)) {
            ghost2--;
            ghostLast2 = "left";
          }
        }
        break;
      case "up":
        if (!barriers.contains(ghost2 - numberInRow)) {
          ghost2 -= numberInRow;
          ghostLast2 = "up";
        } else {
          if (!barriers.contains(ghost2 + 1)) {
            ghost2++;
            ghostLast2 = "right";
          } else if (!barriers.contains(ghost2 - 1)) {
            ghost2--;
            ghostLast2 = "left";
          } else if (!barriers.contains(ghost2 + numberInRow)) {
            ghost2 += numberInRow;
            ghostLast2 = "down";
          }
        }
        break;
      case "down":
        if (!barriers.contains(ghost2 + numberInRow)) {
          ghost2 += numberInRow;
          ghostLast2 = "down";
        } else {
          if (!barriers.contains(ghost2 - 1)) {
            ghost2--;
            ghostLast2 = "left";
          } else if (!barriers.contains(ghost2 + 1)) {
            ghost2++;
            ghostLast2 = "right";
          } else if (!barriers.contains(ghost2 - numberInRow)) {
            ghost2 -= numberInRow;
            ghostLast2 = "up";
          }
        }
        break;
    }
  }

  void moveGhost3() {
    if (paused || preGame) return;
    switch (ghostLast3) {
      case "left":
        if (!barriers.contains(ghost3 - 1)) {
          ghost3--;
        } else {
          if (!barriers.contains(ghost3 + numberInRow)) {
            ghost3 += numberInRow;
            ghostLast3 = "down";
          } else if (!barriers.contains(ghost3 + 1)) {
            ghost3++;
            ghostLast3 = "right";
          } else if (!barriers.contains(ghost3 - numberInRow)) {
            ghost3 -= numberInRow;
            ghostLast3 = "up";
          }
        }
        break;
      case "right":
        if (!barriers.contains(ghost3 + 1)) {
          ghost3++;
        } else {
          if (!barriers.contains(ghost3 - numberInRow)) {
            ghost3 -= numberInRow;
            ghostLast3 = "up";
          } else if (!barriers.contains(ghost3 - 1)) {
            ghost3--;
            ghostLast3 = "left";
          } else if (!barriers.contains(ghost3 + numberInRow)) {
            ghost3 += numberInRow;
            ghostLast3 = "down";
          }
        }
        break;
      case "up":
        if (!barriers.contains(ghost3 - numberInRow)) {
          ghost3 -= numberInRow;
          ghostLast3 = "up";
        } else {
          if (!barriers.contains(ghost3 + 1)) {
            ghost3++;
            ghostLast3 = "right";
          } else if (!barriers.contains(ghost3 - 1)) {
            ghost3--;
            ghostLast3 = "left";
          } else if (!barriers.contains(ghost3 + numberInRow)) {
            ghost3 += numberInRow;
            ghostLast3 = "down";
          }
        }
        break;
      case "down":
        if (!barriers.contains(ghost3 + numberInRow)) {
          ghost3 += numberInRow;
          ghostLast3 = "down";
        } else {
          if (!barriers.contains(ghost3 - 1)) {
            ghost3--;
            ghostLast3 = "left";
          } else if (!barriers.contains(ghost3 + 1)) {
            ghost3++;
            ghostLast3 = "right";
          } else if (!barriers.contains(ghost3 - numberInRow)) {
            ghost3 -= numberInRow;
            ghostLast3 = "up";
          }
        }
        break;
    }
  }

  Widget _buildCoinDot() {
    return Container(
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Color(0xFFFFD54F),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildPipeTile() {
    return MyPixel(
      innerColor: const Color(0xFF2E7D32),
      outerColor: const Color(0xFF1B5E20),
      child: const Text(
        "P",
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color wallInner = Color(0xFF8D2A2A);
    const Color wallOuter = Color(0xFF5C1A1A);
    const Color pathInner = Color(0xFF2A1B14);
    const Color pathOuter = Color(0xFF1B110C);

    return Scaffold(
      backgroundColor: const Color(0xFF14161D),
      body: Column(
        children: [
          Expanded(
            flex: (MediaQuery.of(context).size.height.toInt() * 0.0139).toInt(),
            child: GestureDetector(
              onVerticalDragUpdate: (details) {
                if (details.delta.dy > 0) {
                  setState(() {
                    direction = "down";
                  });
                } else if (details.delta.dy < 0) {
                  setState(() {
                    direction = "up";
                  });
                }
              },
              onHorizontalDragUpdate: (details) {
                if (details.delta.dx > 0) {
                  setState(() {
                    direction = "right";
                  });
                } else if (details.delta.dx < 0) {
                  setState(() {
                    direction = "left";
                  });
                }
              },
              child: GridView.builder(
                padding:
                    (MediaQuery.of(context).size.height.toInt() * 0.0139)
                            .toInt() >
                        10
                    ? const EdgeInsets.only(top: 80)
                    : const EdgeInsets.only(top: 20),
                physics: const NeverScrollableScrollPhysics(),
                itemCount: numberOfSquares,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: numberInRow,
                ),
                itemBuilder: (BuildContext context, int index) {
                  if (player == index) {
                    switch (direction) {
                      case "left":
                        return Transform.rotate(
                          angle: pi,
                          child: MyPlayer(
                            stepToggle: stepToggle,
                            isPowered: powerMode,
                          ),
                        );
                      case "right":
                        return MyPlayer(
                          stepToggle: stepToggle,
                          isPowered: powerMode,
                        );
                      case "up":
                        return Transform.rotate(
                          angle: 3 * pi / 2,
                          child: MyPlayer(
                            stepToggle: stepToggle,
                            isPowered: powerMode,
                          ),
                        );
                      case "down":
                        return Transform.rotate(
                          angle: pi / 2,
                          child: MyPlayer(
                            stepToggle: stepToggle,
                            isPowered: powerMode,
                          ),
                        );
                      default:
                        return MyPlayer(
                          stepToggle: stepToggle,
                          isPowered: powerMode,
                        );
                    }
                  } else if (ghost == index) {
                    return MyGhost(isFrightened: powerMode);
                  } else if (ghost2 == index) {
                    return MyGhost2(isFrightened: powerMode);
                  } else if (ghost3 == index) {
                    return MyGhost3(isFrightened: powerMode);
                  } else if (index == pipeA || index == pipeB) {
                    return _buildPipeTile();
                  } else if (barriers.contains(index)) {
                    return const MyPixel(
                      innerColor: wallInner,
                      outerColor: wallOuter,
                    );
                  } else if (stars.contains(index)) {
                    return MyPath(
                      innerColor: pathInner,
                      outerColor: pathOuter,
                      child: const Icon(
                        Icons.star,
                        size: 14,
                        color: Color(0xFFFFF59D),
                      ),
                    );
                  } else if (preGame || coins.contains(index)) {
                    return MyPath(
                      innerColor: pathInner,
                      outerColor: pathOuter,
                      child: _buildCoinDot(),
                    );
                  } else {
                    return const MyPath(
                      innerColor: pathInner,
                      outerColor: pathOuter,
                    );
                  }
                },
              ),
            ),
          ),
          Expanded(
            child: MarioHud(
              score: score,
              lives: lives,
              powerSeconds: powerSecondsLeft,
              isPaused: paused,
              isReady: preGame,
              onPlay: startGame,
              onTogglePause: _togglePause,
              onReset: _resetGame,
            ),
          ),
        ],
      ),
    );
  }
}
