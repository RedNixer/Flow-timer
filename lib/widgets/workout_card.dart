import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../utils/theme.dart';
import '../utils/app_localizations.dart';
import '../utils/localized_workouts.dart';

class WorkoutCard extends StatelessWidget {
  final Workout workout;
  final VoidCallback onTap;
  final bool isLocked;

  const WorkoutCard({
    super.key,
    required this.workout,
    required this.onTap,
    this.isLocked = false,
  });

  Color _getTypeColor() {
    switch (workout.type) {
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

  IconData _getTypeIcon() {
    switch (workout.type) {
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

  @override
  Widget build(BuildContext context) {
    final color = _getTypeColor();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.backgroundCard,
              AppColors.backgroundCardLight,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // Icon Container
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.3),
                      color.withOpacity(0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: color.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Icon(
                  _getTypeIcon(),
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            LocalizedWorkouts.getTitleFor(workout),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        if (isLocked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.lock,
                                    color: Colors.orange, size: 14),
                                const SizedBox(width: 4),
                                Text('PRO',
                                    style: TextStyle(
                                        color: Colors.orange,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      LocalizedWorkouts.getDescriptionFor(workout),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _InfoChip(
                          icon: Icons.timer,
                          label: workout.isInteractive
                              ? '${workout.totalRounds} rounds'
                              : '${(workout.roundDuration * workout.totalRounds / 60).round()} min',
                          color: color,
                        ),
                        const SizedBox(width: 12),
                        _InfoChip(
                          icon: Icons.whatshot,
                          label: _getIntensityLabel(),
                          color: color,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Arrow
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.arrow_forward_ios,
                  color: color,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getIntensityLabel() {
    switch (workout.type) {
      case WorkoutType.hiit:
        return tr.intensityHigh;
      case WorkoutType.cardio:
        return tr.intensityMedium;
      case WorkoutType.strength:
        return tr.intensityHigh;
      case WorkoutType.combat:
        return tr.intensityHigh;
      case WorkoutType.tabata:
        return tr.intensityMax;
      case WorkoutType.custom:
        return tr.intensityVariable;
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
