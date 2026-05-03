import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('How to Play'),
        backgroundColor: const Color(0xFFE52521),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5C94FC), Color(0xFF0047AB)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInstructionCard(
                  '🕹️ Controls',
                  'Swipe UP, DOWN, LEFT, or RIGHT to move Mario',
                ),
                const SizedBox(height: 15),
                _buildInstructionCard(
                  '🪙 Objective',
                  'Collect all coins and stars while avoiding enemies!',
                ),
                const SizedBox(height: 15),
                _buildInstructionCard(
                  '⭐ Power Stars',
                  'Grab a star to turn enemies blue and eat them for bonus points!',
                ),
                const SizedBox(height: 15),
                _buildInstructionCard(
                  '👻 Enemies',
                  'Boos, Goombas, Koopas, and Shy Guys will chase you!',
                ),
                const SizedBox(height: 15),
                _buildInstructionCard(
                  '⏱️ Time Limit',
                  'You have 3 minutes to collect everything!',
                ),
                const SizedBox(height: 15),
                _buildInstructionCard(
                  '🎯 Scoring',
                  'Coin: 10 pts | Star: 50 pts | Ghost: 200 pts',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionCard(String title, String description) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE52521), width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black26, offset: Offset(0, 4), blurRadius: 4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE52521),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
