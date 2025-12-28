import 'package:flutter/material.dart';

class CustomTimerDisplay extends StatelessWidget {
  final int seconds;
  final bool isResting;

  const CustomTimerDisplay({
    super.key,
    required this.seconds,
    required this.isResting,
  });

  String get _formattedTime {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isResting ? Colors.green : Colors.red,
          width: 8,
        ),
      ),
      child: Text(
        _formattedTime,
        style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontSize: 80,
              fontWeight: FontWeight.bold,
              color: isResting ? Colors.green : Colors.red,
            ),
      ),
    );
  }
}
