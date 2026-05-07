import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  static const _sprites = [
    'lib/images/mario.png',
    'lib/images/boo.png',
    'lib/images/goomba.png',
    'lib/images/koopa.png',
    'lib/images/shyguy.png',
    'lib/images/ghost_scared.png',
  ];

  static final _rng = Random();

  int _spriteIndex = 0;
  Timer? _cycleTimer;

  // Bounce animation for the sprite
  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();

    _spriteIndex = _rng.nextInt(_sprites.length);

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..repeat(reverse: true);

    _bounceAnim = Tween<double>(begin: 0, end: -12).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    // Cycle to a different random sprite every 2 seconds
    _cycleTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      setState(() {
        int next;
        do {
          next = _rng.nextInt(_sprites.length);
        } while (next == _spriteIndex && _sprites.length > 1);
        _spriteIndex = next;
      });
    });
  }

  @override
  void dispose() {
    _cycleTimer?.cancel();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5C94FC), Color(0xFF0047AB)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'MARIO',
                  style: TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE52521),
                    shadows: [
                      Shadow(
                        offset: Offset(4, 4),
                        color: Colors.black54,
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'PAC-MAN',
                  style: TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: Offset(4, 4),
                        color: Colors.black54,
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // Bouncing + cycling sprite showcase
                AnimatedBuilder(
                  animation: _bounceAnim,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _bounceAnim.value),
                      child: child,
                    );
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, anim) => ScaleTransition(
                      scale: anim,
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                    child: Image.asset(
                      _sprites[_spriteIndex],
                      key: ValueKey(_spriteIndex),
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ),

                const SizedBox(height: 36),
                _buildMenuButton(
                  context,
                  'START GAME',
                  const Color(0xFFE52521),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GameScreen()),
                  ),
                ),
                const SizedBox(height: 20),
                _buildMenuButton(
                  context,
                  'HOW TO PLAY',
                  const Color(0xFF00A651),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HowToPlayScreen()),
                  ),
                ),
                const SizedBox(height: 36),
                const Text(
                  'Collect coins & stars!',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    String text,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Colors.white, width: 3),
        ),
        elevation: 8,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
