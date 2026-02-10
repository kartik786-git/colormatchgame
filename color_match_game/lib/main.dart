import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const ColorMatchGameApp());
}

class ColorMatchGameApp extends StatelessWidget {
  const ColorMatchGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Color Match Reflex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF1E1E2C), // Dark background
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
          displayLarge: TextStyle(
              fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white),
          titleLarge: TextStyle(
              fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white70),
        ),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  // Game Configuration
  static const int initialTime = 30;
  static const int timePenalty = 2;

  // State Variables
  int _score = 0;
  int _timeLeft = initialTime;
  int _bestScore = 0;
  bool _isPlaying = false;
  bool _isGameOver = false;

  // Game Data
  final Random _random = Random();
  late String _currentWord;
  late Color _currentColor;
  // Does the word meaning match the text color?
  late bool _isMatch;

  Timer? _timer;

  // Colors & Words Mapping
  final Map<String, Color> _colors = {
    'RED': Colors.red,
    'BLUE': Colors.blue,
    'GREEN': Colors.green,
    'YELLOW': Colors.yellow,
    'ORANGE': Colors.orange,
    'PURPLE': Colors.purple,
  };

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _timeLeft = initialTime;
      _isPlaying = true;
      _isGameOver = false;
    });
    _generateNewColor();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _endGame();
      }
    });
  }

  void _endGame() {
    _timer?.cancel();
    setState(() {
      _isPlaying = false;
      _isGameOver = true;
      if (_score > _bestScore) {
        _bestScore = _score;
      }
    });
  }

  void _generateNewColor() {
    // Pick a random word color meaning
    List<String> keys = _colors.keys.toList();
    String wordKey = keys[_random.nextInt(keys.length)];
    
    // Pick a random display color
    // To ensure fair distribution of matches vs non-matches, we can force it sometimes
    // But pure random is also fine for Stroop. Let's do pure random for now.
    String colorKey = keys[_random.nextInt(keys.length)];
    
    setState(() {
      _currentWord = wordKey;
      _currentColor = _colors[colorKey]!;
      _isMatch = wordKey == colorKey;
    });
  }

  void _handleInput(bool userSaysMatch) {
    if (!_isPlaying) return;

    bool correct = (userSaysMatch && _isMatch) || (!userSaysMatch && !_isMatch);

    if (correct) {
      setState(() {
        _score++;
        // Optional: add minimal time bonus or just keep it simple?
        // User asked for speed increase, maybe implemented as just faster reaction needed
      });
      // Flash generic feedback? Or just simple transition
    } else {
      // Wrong answer
      setState(() {
        _timeLeft = max(0, _timeLeft - timePenalty);
      });
      HapticFeedback.heavyImpact(); // Simple feedback
      // Visual feedback could be a screen shake, but keeping it simple first
    }

    if (_timeLeft <= 0) {
        _endGame();
    } else {
        _generateNewColor();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Top Bar: Timer and Score
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _InfoCard(
                    icon: Icons.timer,
                    label: 'Time',
                    value: '$_timeLeft',
                    isAlert: _timeLeft <= 5,
                  ),
                  _InfoCard(
                    icon: Icons.star,
                    label: 'Score',
                    value: '$_score',
                    isAlert: false,
                  ),
                ],
              ),
              
              const Spacer(),

              // Game Area
              if (!_isPlaying && !_isGameOver) ...[
                // Start Screen
                const Text(
                  'Color Match',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Does the color match the word?',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 50),
                ElevatedButton(
                  onPressed: _startGame,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('TAP TO START', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ] else if (_isGameOver) ...[
                // Game Over Screen
                const Text(
                  'GAME OVER',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Final Score: $_score',
                  style: const TextStyle(fontSize: 28, color: Colors.white),
                ),
                Text(
                  'Best Score: $_bestScore',
                  style: const TextStyle(fontSize: 20, color: Colors.white70),
                ),
                const SizedBox(height: 50),
                ElevatedButton.icon(
                  onPressed: _startGame,
                  icon: const Icon(Icons.refresh),
                  label: const Text('PLAY AGAIN'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                ),
              ] else ...[
                // Gameplay
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Text(
                    _currentWord,
                    key: ValueKey('$_currentWord$_score'), // Unique key to trigger animation
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      color: _currentColor,
                      shadows: [
                        Shadow(
                          blurRadius: 10.0,
                          color: _currentColor.withOpacity(0.5),
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const Spacer(),

              // Controls
              if (_isPlaying) ...[
                Row(
                  children: [
                    Expanded(
                      child: _GameButton(
                        label: 'MATCH',
                        color: Colors.green,
                        icon: Icons.check_circle_outline,
                        onTap: () => _handleInput(true),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _GameButton(
                        label: 'NO MATCH',
                        color: Colors.red,
                        icon: Icons.cancel_outlined,
                        onTap: () => _handleInput(false),
                      ),
                    ),
                  ],
                ),
              ],
              
              if (!_isPlaying && !_isGameOver)
                 Padding(
                   padding: const EdgeInsets.only(top: 20),
                   child: Text(
                     'High Score: $_bestScore',
                     style: const TextStyle(color: Colors.white30),
                   ),
                 ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isAlert;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isAlert ? Colors.red.withOpacity(0.2) : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: isAlert ? Border.all(color: Colors.redAccent) : null,
      ),
      child: Row(
        children: [
          Icon(icon, color: isAlert ? Colors.redAccent : Colors.white70, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  color: isAlert ? Colors.redAccent : Colors.white54,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isAlert ? Colors.redAccent : Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GameButton extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _GameButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color, width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 0,
              )
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
