import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/stats_provider.dart';
import '../utils/theme.dart';
import '../models/workout.dart';

class TimerScreen extends StatefulWidget {
  final Workout? workout;

  const TimerScreen({super.key, this.workout});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  bool _statsSaved = false;
  DateTime? _startTime;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
  }

  void _saveWorkoutStats(TimerProvider timerProvider) {
    if (_statsSaved) return;
    _statsSaved = true;
    
    final statsProvider = Provider.of<StatsProvider>(context, listen: false);
    final durationSeconds = DateTime.now().difference(_startTime!).inSeconds;
    final totalRounds = timerProvider.rounds * timerProvider.cycles;
    
    statsProvider.addTimerStat(
      durationSeconds: durationSeconds,
      roundsCompleted: totalRounds,
      workoutTitle: widget.workout?.title ?? 'Timer Personalizzato',
      workoutType: widget.workout?.type.name ?? 'timer',
    );
    
    // Show completion dialog
    _showCompletionDialog();
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.secondary, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withValues(alpha: 0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events, size: 80, color: Colors.amber)
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.elasticOut)
                  .shimmer(delay: 1000.ms, duration: 1500.ms),
              const SizedBox(height: 16),
              Text(
                'ALLENAMENTO\nCOMPLETATO!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ).animate().fadeIn(delay: 300.ms).moveY(begin: 20, end: 0),
              const SizedBox(height: 24),
              _buildStatSummary(),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(context).pop(); // Close timer screen
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'TORNA ALLA HOME',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 800.ms).scale(delay: 800.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatSummary() {
    final timerProvider = Provider.of<TimerProvider>(context, listen: false);
    final duration = DateTime.now().difference(_startTime!);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildDialogStat('DURATA', '${minutes}m ${seconds}s'),
        _buildDialogStat('ROUND', '${timerProvider.rounds * timerProvider.cycles}'),
      ],
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildDialogStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatTime(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final timerProvider = Provider.of<TimerProvider>(context);
    final phase = timerProvider.phase;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Phase-based colors
    Color primaryColor;
    String phaseLabel;
    String phaseEmoji;
    
    switch (phase) {
      case TimerPhase.exercise:
        primaryColor = AppColors.primaryStart;
        phaseLabel = 'ROUND ${timerProvider.currentRound}';
        phaseEmoji = '🔥';
        break;
      case TimerPhase.rest:
        primaryColor = AppColors.accent;
        phaseLabel = 'RIPOSO';
        phaseEmoji = '😮‍💨';
        break;
      case TimerPhase.cycleRest:
        primaryColor = Colors.deepPurple;
        phaseLabel = 'PAUSA CICLO';
        phaseEmoji = '☕';
        break;
      case TimerPhase.finished:
        primaryColor = AppColors.secondary;
        phaseLabel = 'COMPLETATO!';
        phaseEmoji = '🏆';
        // Auto-save stats when workout completes
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _saveWorkoutStats(timerProvider);
        });
        break;
    }

    // Responsive sizes with Settings font size
    final settingsProvider = SettingsProvider();
    final fontMultiplier = settingsProvider.fontSize == FontSizeOption.small ? 0.7
        : settingsProvider.fontSize == FontSizeOption.large ? 1.4 : 1.0;
    
    final timerSize = isLandscape 
        ? (screenHeight * 0.5).clamp(120.0, 200.0)
        : (screenWidth * 0.6).clamp(200.0, 280.0) * fontMultiplier;
    final fontSize = (isLandscape ? 48.0 : 72.0) * fontMultiplier;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: isLandscape 
            ? _buildLandscapeLayout(context, timerProvider, phase, primaryColor, phaseLabel, phaseEmoji, timerSize, fontSize)
            : _buildPortraitLayout(context, timerProvider, phase, primaryColor, phaseLabel, phaseEmoji, timerSize, fontSize),
      ),
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    TimerProvider timerProvider,
    TimerPhase phase,
    Color primaryColor,
    String phaseLabel,
    String phaseEmoji,
    double timerSize,
    double fontSize,
  ) {
    return Column(
      children: [
        _buildHeader(context, timerProvider),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                _buildStatusBadge(context, primaryColor, phaseLabel, phaseEmoji),
                const SizedBox(height: 12),
                _buildRoundCounter(context, timerProvider, phase),
                const SizedBox(height: 30),
                _buildTimerCircle(context, timerProvider, primaryColor, phase, timerSize, fontSize),
                const SizedBox(height: 40),
                _buildControls(context, timerProvider, primaryColor),
                const SizedBox(height: 20),
                _buildSecondaryControls(context, timerProvider),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLandscapeLayout(
    BuildContext context,
    TimerProvider timerProvider,
    TimerPhase phase,
    Color primaryColor,
    String phaseLabel,
    String phaseEmoji,
    double timerSize,
    double fontSize,
  ) {
    return Row(
      children: [
        // Left side - Timer
        Expanded(
          flex: 3,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStatusBadge(context, primaryColor, phaseLabel, phaseEmoji, compact: true),
              const SizedBox(height: 8),
              _buildTimerCircle(context, timerProvider, primaryColor, phase, timerSize, fontSize),
            ],
          ),
        ),
        // Right side - Controls
        Expanded(
          flex: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.workout?.title ?? 'TRAINING',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildRoundCounter(context, timerProvider, phase),
              const SizedBox(height: 20),
              _buildLandscapeControls(context, timerProvider, primaryColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, TimerProvider timerProvider) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              timerProvider.resetTimer();
              Navigator.of(context).pop();
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 20),
            ),
          ),
          Column(
            children: [
              Text(
                widget.workout?.title ?? 'TRAINING',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (timerProvider.cycles > 1)
                Text(
                  'Ciclo ${timerProvider.currentCycle} di ${timerProvider.cycles}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, Color primaryColor, String phaseLabel, String phaseEmoji, {bool compact = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 24,
        vertical: compact ? 8 : 12,
      ),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: primaryColor.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Text(
        '$phaseEmoji $phaseLabel',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: primaryColor,
          fontWeight: FontWeight.bold,
          fontSize: compact ? 14 : 18,
        ),
      ),
    );
  }

  Widget _buildRoundCounter(BuildContext context, TimerProvider timerProvider, TimerPhase phase) {
    return Text(
      phase == TimerPhase.finished
          ? 'Ottimo lavoro!'
          : 'Round ${timerProvider.currentRound} di ${timerProvider.rounds}',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildTimerCircle(BuildContext context, TimerProvider timerProvider, Color primaryColor, TimerPhase phase, double size, double fontSize) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: size + 30,
          height: size + 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                primaryColor.withValues(alpha: 0.2),
                primaryColor.withValues(alpha: 0.05),
                Colors.transparent,
              ],
            ),
          ),
        ),
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: _calculateProgress(timerProvider),
            strokeWidth: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _formatTime(timerProvider.timeLeft),
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            Text(
              _getPhaseText(phase),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context, TimerProvider timerProvider, Color primaryColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SummaryCounter(
          value: timerProvider.rounds - timerProvider.currentRound + 1,
          label: 'ROUND\nRIMASTI',
          color: AppColors.secondary,
        ),
        const SizedBox(width: 24),
        _buildPlayButton(timerProvider, primaryColor),
        const SizedBox(width: 24),
        _SummaryCounter(
          value: timerProvider.cycles - timerProvider.currentCycle + 1,
          label: 'CICLI\nRIMASTI',
          color: AppColors.accent,
        ),
      ],
    );
  }

  Widget _buildLandscapeControls(BuildContext context, TimerProvider timerProvider, Color primaryColor) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SummaryCounter(
              value: timerProvider.rounds - timerProvider.currentRound + 1,
              label: 'ROUND',
              color: AppColors.secondary,
              compact: true,
            ),
            const SizedBox(width: 30),
            _SummaryCounter(
              value: timerProvider.cycles - timerProvider.currentCycle + 1,
              label: 'CICLI',
              color: AppColors.accent,
              compact: true,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSmallButton(Icons.refresh, () => timerProvider.resetTimer()),
            const SizedBox(width: 16),
            _buildPlayButton(timerProvider, primaryColor, size: 70),
            const SizedBox(width: 16),
            _buildSmallButton(Icons.stop_rounded, () {
              timerProvider.resetTimer();
              Navigator.of(context).pop();
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildPlayButton(TimerProvider timerProvider, Color primaryColor, {double size = 88}) {
    return GestureDetector(
      onTap: () {
        if (timerProvider.isRunning) {
          timerProvider.pauseTimer();
        } else {
          timerProvider.startTimer();
        }
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [primaryColor, primaryColor.withValues(alpha: 0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.5),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          timerProvider.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: size * 0.5,
        ),
      ),
    );
  }

  Widget _buildSmallButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.1),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _buildSecondaryControls(BuildContext context, TimerProvider timerProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSmallButton(Icons.refresh, () => timerProvider.resetTimer()),
        const SizedBox(width: 24),
        _buildSmallButton(Icons.stop_rounded, () {
          timerProvider.resetTimer();
          Navigator.of(context).pop();
        }),
      ],
    );
  }

  String _getPhaseText(TimerPhase phase) {
    switch (phase) {
      case TimerPhase.exercise:
        return 'FIGHT!';
      case TimerPhase.rest:
        return 'RIPOSA';
      case TimerPhase.cycleRest:
        return 'PAUSA';
      case TimerPhase.finished:
        return 'FINITO!';
    }
  }

  double _calculateProgress(TimerProvider provider) {
    switch (provider.phase) {
      case TimerPhase.exercise:
        if (provider.exerciseTime == 0) return 1.0;
        return provider.timeLeft / provider.exerciseTime;
      case TimerPhase.rest:
        if (provider.restTime == 0) return 1.0;
        return provider.timeLeft / provider.restTime;
      case TimerPhase.cycleRest:
        if (provider.cycleRestTime == 0) return 1.0;
        return provider.timeLeft / provider.cycleRestTime;
      case TimerPhase.finished:
        return 1.0;
    }
  }
}

class _SummaryCounter extends StatelessWidget {
  final int value;
  final String label;
  final Color color;
  final bool compact;

  const _SummaryCounter({
    required this.value,
    required this.label,
    required this.color,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: compact ? 28 : 36,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: color.withValues(alpha: 0.8),
            fontWeight: FontWeight.w600,
            fontSize: compact ? 10 : 11,
          ),
        ),
      ],
    );
  }
}
