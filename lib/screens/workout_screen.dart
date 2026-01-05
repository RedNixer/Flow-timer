import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/workout_provider.dart';
import '../providers/timer_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/workout_card.dart';
import '../utils/theme.dart';
import '../utils/app_localizations.dart';
import '../utils/localized_workouts.dart';
import '../models/workout.dart';
import '../services/ad_service.dart';
import 'timer_screen.dart';
import 'reaction_game_screen.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  WorkoutType? _selectedFilter; // null = All

  @override
  Widget build(BuildContext context) {
    final workoutProvider = Provider.of<WorkoutProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final allWorkouts = workoutProvider.workouts;

    // Filter workouts based on selection
    final workouts = _selectedFilter == null
        ? allWorkouts
        : allWorkouts.where((w) => w.type == _selectedFilter).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              tr.chooseYourWorkout,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              tr.selectProgram,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 24),

            // Filter Chips (Functional)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: tr.allFilter,
                    isSelected: _selectedFilter == null,
                    onTap: () => setState(() => _selectedFilter = null),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'HIIT',
                    color: AppColors.primaryStart,
                    isSelected: _selectedFilter == WorkoutType.hiit,
                    onTap: () =>
                        setState(() => _selectedFilter = WorkoutType.hiit),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Cardio',
                    color: AppColors.secondary,
                    isSelected: _selectedFilter == WorkoutType.cardio,
                    onTap: () =>
                        setState(() => _selectedFilter = WorkoutType.cardio),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: tr.strengthFilter,
                    color: AppColors.accent,
                    isSelected: _selectedFilter == WorkoutType.strength,
                    onTap: () =>
                        setState(() => _selectedFilter = WorkoutType.strength),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Combat',
                    color: AppColors.primaryEnd,
                    isSelected: _selectedFilter == WorkoutType.combat,
                    onTap: () =>
                        setState(() => _selectedFilter = WorkoutType.combat),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Tabata',
                    color: Colors.orange,
                    isSelected: _selectedFilter == WorkoutType.tabata,
                    onTap: () =>
                        setState(() => _selectedFilter = WorkoutType.tabata),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Workout List
            if (workouts.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.fitness_center_outlined,
                        size: 64,
                        color: AppColors.textSecondary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        tr.noWorkoutFound,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._buildWorkoutSections(
                  context, workouts, workoutProvider, authProvider),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildWorkoutSections(
    BuildContext context,
    List<Workout> workouts,
    WorkoutProvider workoutProvider,
    AuthProvider authProvider,
  ) {
    // Separate team workouts from regular workouts
    final teamWorkouts =
        workouts.where((w) => w.id.startsWith('team_')).toList();
    final regularWorkouts =
        workouts.where((w) => !w.id.startsWith('team_')).toList();

    List<Widget> widgets = [];

    // Team workouts section
    if (teamWorkouts.isNotEmpty) {
      widgets.add(_buildSectionHeader(
        context,
        icon: Icons.emoji_events,
        title: tr.teamWorkouts,
        subtitle: tr.createdByCoach,
        color: AppColors.primaryStart,
      ));

      for (final workout in teamWorkouts) {
        widgets.add(WorkoutCard(
          workout: workout,
          isLocked: false, // Team workouts are always unlocked
          onTap: () => _startWorkout(context, workout),
        ));
      }

      // Divider between sections
      if (regularWorkouts.isNotEmpty) {
        widgets.add(const SizedBox(height: 24));
        widgets.add(Divider(
            color: AppColors.textSecondary.withOpacity(0.2), thickness: 1));
        widgets.add(const SizedBox(height: 16));
      }
    }

    // Regular workouts section
    if (regularWorkouts.isNotEmpty) {
      widgets.add(_buildSectionHeader(
        context,
        icon: Icons.fitness_center,
        title: tr.generalWorkouts,
        subtitle: tr.standardPrograms,
        color: AppColors.secondary,
      ));

      for (final workout in regularWorkouts) {
        widgets.add(WorkoutCard(
          workout: workout,
          isLocked: !authProvider.isPremium &&
              workout.isPremium &&
              !workoutProvider.isWorkoutUnlocked(workout),
          onTap: () => _startWorkout(context, workout),
        ));
      }
    }

    return widgets;
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _startWorkout(BuildContext context, Workout workout) {
    final workoutProvider =
        Provider.of<WorkoutProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Premium users get all workouts unlocked - no ads!
    if (authProvider.isPremium) {
      _showInstructionsDialog(context, workout);
      return;
    }

    // Check if workout is premium and locked
    if (workout.isPremium && !workoutProvider.isWorkoutUnlocked(workout)) {
      _showUnlockDialog(context, workout);
    } else {
      // Show instructions dialog
      _showInstructionsDialog(context, workout);
    }
  }

  void _showUnlockDialog(BuildContext context, Workout workout) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.lock, color: AppColors.primaryStart, size: 28),
            const SizedBox(width: 12),
            Text(tr.premiumWorkout, style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${tr.watchVideoToUnlock} "${workout.title}" ${tr.for24Hours}',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryStart.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.play_circle_fill,
                      color: AppColors.primaryStart, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tr.videoAbout30Sec,
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr.cancel,
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              _watchVideoAndUnlock(context, workout);
            },
            icon: const Icon(Icons.play_arrow, color: Colors.white),
            label: Text(tr.watchVideo, style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryStart,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _watchVideoAndUnlock(
      BuildContext context, Workout workout) async {
    final workoutProvider =
        Provider.of<WorkoutProvider>(context, listen: false);

    // Show loading
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr.loadingVideo),
        duration: Duration(seconds: 1),
      ),
    );

    final success = await AdService().showRewardedAd(
      onUserEarnedReward: (ad, reward) async {
        // Unlock the workout for 24 hours
        await workoutProvider.unlockWorkout(workout.id);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('🎉 "${workout.title}" ${tr.workoutUnlocked}'),
              backgroundColor: Colors.green,
            ),
          );

          // Now show the instructions dialog
          _showInstructionsDialog(context, workout);
        }
      },
      onAdDismissed: () {
        debugPrint('Ad dismissed');
      },
      onAdFailed: (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(tr.videoNotAvailable),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );

    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr.videoNotReady),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _showInstructionsDialog(BuildContext context, Workout workout) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Workout Title
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                _getTypeColor(workout.type),
                                _getTypeColor(workout.type).withOpacity(0.7),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _getTypeIcon(workout.type),
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                LocalizedWorkouts.getTitleFor(workout),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                              ),
                              Text(
                                LocalizedWorkouts.getDescriptionFor(workout),
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Workout Details
                    if (!workout.isInteractive) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildDetailItem('Round', '${workout.totalRounds}',
                                Icons.repeat),
                            _buildDetailItem('Lavoro',
                                '${workout.roundDuration}s', Icons.timer),
                            _buildDetailItem('Riposo',
                                '${workout.restDuration}s', Icons.pause_circle),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Instructions
                    if (LocalizedWorkouts.getInstructionsFor(workout) !=
                        null) ...[
                      Text(
                        tr.instructions,
                        style: TextStyle(
                          color: _getTypeColor(workout.type),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _getTypeColor(workout.type).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getTypeColor(workout.type).withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          LocalizedWorkouts.getInstructionsFor(workout)!,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Start Button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Close bottom sheet
                    _launchWorkout(context, workout);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _getTypeColor(workout.type),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_arrow_rounded, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        tr.startWorkoutBtn,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Color _getTypeColor(WorkoutType type) {
    switch (type) {
      case WorkoutType.hiit:
        return AppColors.primaryStart;
      case WorkoutType.cardio:
        return AppColors.secondary;
      case WorkoutType.strength:
        return AppColors.accent;
      case WorkoutType.combat:
        return AppColors.primaryEnd;
      case WorkoutType.tabata:
        return Colors.orange;
      case WorkoutType.custom:
        return Colors.purple;
    }
  }

  IconData _getTypeIcon(WorkoutType type) {
    switch (type) {
      case WorkoutType.hiit:
        return Icons.local_fire_department;
      case WorkoutType.cardio:
        return Icons.directions_run;
      case WorkoutType.strength:
        return Icons.fitness_center;
      case WorkoutType.combat:
        return Icons.sports_mma;
      case WorkoutType.tabata:
        return Icons.timer;
      case WorkoutType.custom:
        return Icons.tune;
    }
  }

  void _launchWorkout(BuildContext context, Workout workout) {
    if (workout.isInteractive) {
      // Open Reaction Game
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              ReactionGameScreen(workout: workout),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      );
    } else {
      // Configure timer and open Timer Screen
      final timerProvider = Provider.of<TimerProvider>(context, listen: false);
      timerProvider.configureFromWorkout(workout);

      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              TimerScreen(workout: workout),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.1, 0),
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
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.primaryStart;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [chipColor, chipColor.withOpacity(0.8)],
                )
              : null,
          color: isSelected ? null : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isSelected ? Colors.transparent : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
