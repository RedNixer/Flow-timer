import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/theme.dart';
import '../models/workout.dart';
import '../services/audio_service.dart';

// Game states for Reaction Game
enum GameState { waiting, ready, react, tooEarly, result, finished }

class ReactionGameScreen extends StatefulWidget {
  final Workout workout;

  const ReactionGameScreen({super.key, required this.workout});

  @override
  State<ReactionGameScreen> createState() => _ReactionGameScreenState();
}

class _ReactionGameScreenState extends State<ReactionGameScreen> {
  GameState _gameState = GameState.waiting;
  int _currentRound = 0;
  List<int> _reactionTimes = [];
  DateTime? _signalTime;
  Timer? _waitTimer;
  final Random _random = Random();
  final AudioService _audioService = AudioService();

  @override
  void initState() {
    super.initState();
    _startNewRound();
  }

  @override
  void dispose() {
    _waitTimer?.cancel();
    super.dispose();
  }

  void _startNewRound() {
    if (_currentRound >= widget.workout.totalRounds) {
      setState(() {
        _gameState = GameState.finished;
      });
      // Use beep instead of voice
      _audioService.playCountdownBeep();
      return;
    }

    setState(() {
      _gameState = GameState.ready;
    });

    // Random delay between 1.5 and 4 seconds
    final delay = 1500 + _random.nextInt(2500);
    _waitTimer = Timer(Duration(milliseconds: delay), () {
      if (_gameState == GameState.ready) {
        setState(() {
          _gameState = GameState.react;
          _signalTime = DateTime.now();
        });
        // Haptic feedback + beep (no voice)
        _audioService.playCountdownBeep();
      }
    });
  }

  void _handleTap() {
    if (_gameState == GameState.ready) {
      // Tapped too early!
      _waitTimer?.cancel();
      _audioService.vibrateShort();
      setState(() {
        _gameState = GameState.tooEarly;
      });
      Future.delayed(const Duration(seconds: 2), () {
        _startNewRound();
      });
    } else if (_gameState == GameState.react) {
      // Good reaction!
      final reactionTime =
          DateTime.now().difference(_signalTime!).inMilliseconds;
      _reactionTimes.add(reactionTime);
      _currentRound++;
      _audioService.vibrateLong();

      setState(() {
        _gameState = GameState.result;
      });

      Future.delayed(const Duration(milliseconds: 1500), () {
        _startNewRound();
      });
    }
  }

  int get _averageTime {
    if (_reactionTimes.isEmpty) return 0;
    return (_reactionTimes.reduce((a, b) => a + b) / _reactionTimes.length)
        .round();
  }

  int get _bestTime {
    if (_reactionTimes.isEmpty) return 0;
    return _reactionTimes.reduce(min);
  }

  int get _worstTime {
    if (_reactionTimes.isEmpty) return 0;
    return _reactionTimes.reduce(max);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: GestureDetector(
        onTap: _handleTap,
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: SizedBox.expand(
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (_gameState) {
      case GameState.waiting:
      case GameState.ready:
        return AppColors.backgroundDark;
      case GameState.react:
        return AppColors.accent;
      case GameState.tooEarly:
        return AppColors.primaryEnd;
      case GameState.result:
        return AppColors.backgroundDark;
      case GameState.finished:
        return AppColors.backgroundDark;
    }
  }

  Widget _buildContent() {
    switch (_gameState) {
      case GameState.waiting:
      case GameState.ready:
        return _buildWaitingScreen();
      case GameState.react:
        return _buildReactScreen();
      case GameState.tooEarly:
        return _buildTooEarlyScreen();
      case GameState.result:
        return _buildResultScreen();
      case GameState.finished:
        return _buildFinishedScreen();
    }
  }

  Widget _buildWaitingScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.hourglass_empty,
          size: 100,
          color: AppColors.textSecondary,
        ),
        const SizedBox(height: 30),
        Text(
          'Wait for it...',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          'Round ${_currentRound + 1} of ${widget.workout.totalRounds}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 50),
        Text(
          'Tap when the screen turns GREEN',
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildReactScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.touch_app,
          size: 150,
          color: Colors.white,
        ),
        const SizedBox(height: 30),
        Text(
          'TAP NOW!',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildTooEarlyScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.warning_rounded,
          size: 120,
          color: Colors.white,
        ),
        const SizedBox(height: 30),
        Text(
          'Too Early!',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 10),
        Text(
          'Wait for the green screen',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white70,
              ),
        ),
      ],
    );
  }

  Widget _buildResultScreen() {
    final lastTime = _reactionTimes.last;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${lastTime}ms',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: _getTimeColor(lastTime),
              ),
        ),
        const SizedBox(height: 20),
        Text(
          _getTimeRating(lastTime),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: _getTimeColor(lastTime),
              ),
        ),
        const SizedBox(height: 30),
        Text(
          'Round $_currentRound of ${widget.workout.totalRounds}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }

  Widget _buildFinishedScreen() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.emoji_events,
              size: 80,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'Training Complete!',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 40),

          // Stats
          _StatRow(
              label: 'Average',
              value: '${_averageTime}ms',
              color: AppColors.secondary),
          const SizedBox(height: 16),
          _StatRow(
              label: 'Best', value: '${_bestTime}ms', color: AppColors.accent),
          const SizedBox(height: 16),
          _StatRow(
              label: 'Worst',
              value: '${_worstTime}ms',
              color: AppColors.primaryStart),

          const SizedBox(height: 50),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryStart,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Done',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getTimeColor(int ms) {
    if (ms < 200) return AppColors.accent;
    if (ms < 300) return AppColors.secondary;
    if (ms < 400) return Colors.orange;
    return AppColors.primaryStart;
  }

  String _getTimeRating(int ms) {
    if (ms < 200) return '🔥 Incredible!';
    if (ms < 250) return '⚡ Excellent!';
    if (ms < 300) return '👍 Good!';
    if (ms < 400) return '👌 Average';
    return '😅 Keep practicing!';
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
