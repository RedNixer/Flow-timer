import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../providers/stats_provider.dart';
import '../../providers/timer_provider.dart';
import '../../providers/workout_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/gradient_components.dart';
import '../../utils/theme.dart';
import '../../utils/app_localizations.dart';
import '../../models/workout.dart';
import '../timer_screen.dart';
import '../timer_config_screen.dart';
import '../my_circuits_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final statsProvider = Provider.of<StatsProvider>(context);
    // Watch settings for language changes
    Provider.of<SettingsProvider>(context);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome Header
            Text(
              tr.readyToTrain,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              tr.yourJourneyStarts,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 30),

            // Stats Row
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.local_fire_department,
                    iconColor: AppColors.primaryStart,
                    value: '${statsProvider.streak}',
                    label: tr.daysStreak,
                    gradientColors: [
                      AppColors.primaryStart.withValues(alpha: 0.2),
                      AppColors.primaryEnd.withValues(alpha: 0.1),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _StatCard(
                    icon: Icons.fitness_center,
                    iconColor: AppColors.secondary,
                    value: '${statsProvider.stats.length}',
                    label: tr.workouts,
                    gradientColors: [
                      AppColors.secondary.withValues(alpha: 0.2),
                      AppColors.secondary.withValues(alpha: 0.1),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),

            // Quick Start Button
            Center(
              child: Column(
                children: [
                  PulsingButton(
                    onPressed: () {
                      // Navigate to Timer Configuration Screen
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  const TimerConfigScreen(),
                          transitionsBuilder:
                              (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.1),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                )),
                                child: child,
                              ),
                            );
                          },
                        ),
                      );
                    },
                    size: 180,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.play_arrow_rounded,
                          size: 72,
                          color: Colors.white,
                        ),
                        Text(
                          tr.startBtn,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    tr.tapToStart,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),

            // Quick Actions
            Text(
              tr.quickActions,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            // My Circuits Button (above quick actions)
            _buildMyCircuitsButton(context),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.local_fire_department,
                    label: 'HIIT',
                    color: const Color(0xFFFF6B35),
                    onTap: () => _startWorkoutByType(context, WorkoutType.hiit),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.timer,
                    label: 'Tabata',
                    color: Colors.orange,
                    onTap: () =>
                        _startWorkoutByType(context, WorkoutType.tabata),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.directions_run,
                    label: 'Cardio',
                    color: const Color(0xFF00D9FF),
                    onTap: () =>
                        _startWorkoutByType(context, WorkoutType.cardio),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.flash_on,
                    label: tr.reaction,
                    color: Colors.purple,
                    onTap: () => _startReactionGame(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyCircuitsButton(BuildContext context) {
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isPremium = authProvider.isPremium;
    final customCount = workoutProvider.customWorkouts.length;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MyCircuitsScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryStart.withOpacity(0.2),
              AppColors.primaryEnd.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryStart.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryStart, AppColors.primaryEnd],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.folder_special, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr.myCircuits,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    isPremium
                        ? '$customCount ${tr.circuitsSaved}'
                        : '$customCount/3 ${tr.circuitsSaved}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  void _startWorkoutByType(BuildContext context, WorkoutType type) {
    final workout = Workout.defaultWorkouts.firstWhere((w) => w.type == type);

    if (workout.isInteractive) {
      // Navigate to Reaction Game
      Navigator.of(context).pushNamed('/reaction', arguments: workout);
    } else {
      // Configure timer and navigate
      final timerProvider = Provider.of<TimerProvider>(context, listen: false);
      timerProvider.configureFromWorkout(workout);

      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TimerScreen(workout: workout)),
      );
    }
  }

  void _startReactionGame(BuildContext context) {
    // Find the reaction test workout
    final workout = Workout.defaultWorkouts.firstWhere(
      (w) => w.id == 'reaction_test',
      orElse: () => Workout.defaultWorkouts.first,
    );
    Navigator.of(context).pushNamed('/reaction', arguments: workout);
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final List<Color> gradientColors;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: iconColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 32)
              .animate(
                onPlay: (controller) => icon == Icons.local_fire_department
                    ? controller.repeat(reverse: true)
                    : null,
              )
              .scale(
                  duration: 1500.ms,
                  begin: const Offset(1, 1),
                  end: icon == Icons.local_fire_department
                      ? const Offset(1.2, 1.2)
                      : const Offset(1, 1)),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          )
              .animate()
              .fadeIn(duration: 800.ms)
              .slideY(begin: 0.5, end: 0, curve: Curves.easeOutQuad),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ).animate().fadeIn(delay: 200.ms, duration: 800.ms),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
