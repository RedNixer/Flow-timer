import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';
import '../utils/theme.dart';
import '../utils/app_localizations.dart';
import 'timer_screen.dart';

class TimerConfigScreen extends StatefulWidget {
  const TimerConfigScreen({super.key});

  @override
  State<TimerConfigScreen> createState() => _TimerConfigScreenState();
}

class _TimerConfigScreenState extends State<TimerConfigScreen> {
  int _exerciseTime = 60;
  int _restTime = 20;
  int _rounds = 3;
  int _cycles = 2;
  int _cycleRestTime = 60;

  int get _totalDuration {
    final exerciseTotal = _exerciseTime * _rounds * _cycles;
    final restTotal = _restTime * (_rounds - 1) * _cycles;
    final cycleRestTotal = _cycleRestTime * (_cycles - 1);
    return exerciseTotal + restTotal + cycleRestTotal;
  }

  String _formatDuration(int seconds) {
    if (seconds >= 3600) {
      final hours = (seconds / 3600).floor();
      final mins = ((seconds % 3600) / 60).floor();
      return '${hours}h ${mins}m';
    } else if (seconds >= 60) {
      final mins = (seconds / 60).floor();
      final secs = seconds % 60;
      return secs > 0 ? '${mins}m ${secs}s' : '${mins}m';
    }
    return '${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),

            // Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Work Time
                    _SettingRow(
                      title: tr.workTime,
                      value: _exerciseTime,
                      color: AppColors.primaryStart,
                      icon: Icons.fitness_center,
                      min: 10,
                      max: 300,
                      step: 5,
                      formatValue: _formatDuration,
                      onChanged: (v) => setState(() => _exerciseTime = v),
                    ),

                    // Rest Time
                    _SettingRow(
                      title: tr.restTimeSetting,
                      value: _restTime,
                      color: AppColors.accent,
                      icon: Icons.pause_circle_outline,
                      min: 5,
                      max: 120,
                      step: 5,
                      formatValue: _formatDuration,
                      onChanged: (v) => setState(() => _restTime = v),
                    ),

                    const SizedBox(height: 8),

                    // Rounds & Cycles - Simplified inline
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundCard,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          // Rounds
                          Expanded(
                            child: _InlineCounter(
                              title: tr.round,
                              value: _rounds,
                              color: AppColors.secondary,
                              icon: Icons.repeat,
                              min: 1,
                              max: 20,
                              onChanged: (v) => setState(() => _rounds = v),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 50,
                            color: Colors.white.withValues(alpha: 0.1),
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          // Cycles
                          Expanded(
                            child: _InlineCounter(
                              title: tr.cycles,
                              value: _cycles,
                              color: Colors.purple,
                              icon: Icons.loop,
                              min: 1,
                              max: 10,
                              onChanged: (v) => setState(() => _cycles = v),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Cycle Rest Time
                    _SettingRow(
                      title: tr.restBetweenCycles,
                      value: _cycleRestTime,
                      color: Colors.deepPurple,
                      icon: Icons.coffee,
                      min: 10,
                      max: 180,
                      step: 10,
                      formatValue: _formatDuration,
                      onChanged: (v) => setState(() => _cycleRestTime = v),
                    ),

                    const SizedBox(height: 16),

                    // Summary Card
                    _buildSummary(),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),

            // Start Button
            _buildStartButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  const Icon(Icons.arrow_back, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr.configureTimer,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  '${tr.totalDurationLabel}: ${_formatDuration(_totalDuration)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.accent,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.backgroundCard,
            AppColors.backgroundCardLight,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryStart.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            tr.summary,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 2,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SummaryItem(
                icon: Icons.fitness_center,
                value: _formatDuration(_exerciseTime),
                label: tr.workLabel,
                color: AppColors.primaryStart,
              ),
              _SummaryItem(
                icon: Icons.pause,
                value: _formatDuration(_restTime),
                label: tr.restLabel,
                color: AppColors.accent,
              ),
              _SummaryItem(
                icon: Icons.repeat,
                value: '$_rounds × $_cycles',
                label: 'R × C',
                color: AppColors.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStartButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: _startTimer,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryStart.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 28),
              const SizedBox(width: 8),
              Text(
                tr.startTimer,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startTimer() {
    HapticFeedback.mediumImpact();
    final timerProvider = Provider.of<TimerProvider>(context, listen: false);
    timerProvider.configure(
      exerciseTime: _exerciseTime,
      restTime: _restTime,
      rounds: _rounds,
      cycles: _cycles,
      cycleRestTime: _cycleRestTime,
    );

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const TimerScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }
}

// Full-width setting row with slider
class _SettingRow extends StatelessWidget {
  final String title;
  final int value;
  final Color color;
  final IconData icon;
  final int min;
  final int max;
  final int step;
  final String Function(int) formatValue;
  final ValueChanged<int> onChanged;

  const _SettingRow({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
    required this.min,
    required this.max,
    required this.step,
    required this.formatValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  formatValue(value),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              GestureDetector(
                onTap: value > min
                    ? () => onChanged((value - step).clamp(min, max))
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: value > min
                        ? color.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.remove,
                    color: value > min ? color : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: color,
                    inactiveTrackColor: color.withValues(alpha: 0.2),
                    thumbColor: color,
                    overlayColor: color.withValues(alpha: 0.1),
                    trackHeight: 6,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 10),
                  ),
                  child: Slider(
                    value: value.toDouble(),
                    min: min.toDouble(),
                    max: max.toDouble(),
                    divisions: ((max - min) / step).round(),
                    onChanged: (v) => onChanged(v.round()),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: value < max
                    ? () => onChanged((value + step).clamp(min, max))
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: value < max
                        ? color.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.add,
                    color: value < max ? color : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Inline counter for rounds/cycles - simpler layout
class _InlineCounter extends StatelessWidget {
  final String title;
  final int value;
  final Color color;
  final IconData icon;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _InlineCounter({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: value > min ? () => onChanged(value - 1) : null,
              child: Icon(
                Icons.remove_circle,
                color: value > min ? color : AppColors.textSecondary,
                size: 28,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '$value',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            GestureDetector(
              onTap: value < max ? () => onChanged(value + 1) : null,
              child: Icon(
                Icons.add_circle,
                color: value < max ? color : AppColors.textSecondary,
                size: 28,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _SummaryItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      ],
    );
  }
}
