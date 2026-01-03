import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/stats_provider.dart';
import '../utils/theme.dart';
import '../utils/app_localizations.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final statsProvider = Provider.of<StatsProvider>(context);
    final stats = statsProvider.stats;

    // Calculate stats
    final totalWorkouts = stats.length;
    final totalMinutes =
        stats.fold<int>(0, (sum, item) => sum + item.durationSeconds) ~/ 60;
    final caloriesBurned = totalMinutes * 12; // Est. 12 kcal/min
    final dailyStreak = statsProvider.streak;

    // Weekly Goal Calculation (Goal: 150 mins/week)
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final thisWeekStats = stats.where((s) => s.date.isAfter(startOfWeek));
    final thisWeekMinutes =
        thisWeekStats.fold<int>(0, (sum, item) => sum + item.durationSeconds) ~/
            60;
    final weeklyGoalPercent = (thisWeekMinutes / 150).clamp(0.0, 1.0);

    // Calculate workout type distribution
    final workoutTypeCounts = <String, int>{};
    for (var stat in stats) {
      workoutTypeCounts[stat.workoutType] =
          (workoutTypeCounts[stat.workoutType] ?? 0) + 1;
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        title: Text(
          tr.workoutOverview,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.secondary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section: Circular Progress & Stats
            Row(
              children: [
                // Circular Progress
                Expanded(
                  flex: 2,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: double.infinity,
                          child: CircularProgressIndicator(
                            value: weeklyGoalPercent,
                            strokeWidth: 12,
                            backgroundColor: AppColors.surface,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.secondary),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              tr.weeklyGoal,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(weeklyGoalPercent * 100).toInt()}%',
                              style: TextStyle(
                                color: AppColors.secondary,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                // Stats Column
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatRow(
                          tr.workoutsLabel, '$totalWorkouts', AppColors.accent),
                      const SizedBox(height: 16),
                      _buildStatRow(
                          tr.caloriesBurned,
                          NumberFormat('#,###').format(caloriesBurned),
                          AppColors.primaryStart),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Detailed Stats Grid
            _buildDetailedStatsSection(stats, thisWeekMinutes),
            const SizedBox(height: 32),

            // Daily Streak Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryStart.withOpacity(0.2),
                    AppColors.primaryEnd.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: AppColors.primaryStart.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.primaryStart.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.local_fire_department,
                        color: AppColors.primaryStart, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr.dailyStreak,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '$dailyStreak',
                              style: TextStyle(
                                color: AppColors.primaryStart,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              dailyStreak == 1 ? tr.day : tr.days,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (dailyStreak >= 7)
                    Icon(Icons.emoji_events, color: Colors.amber, size: 32),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Line Chart: Progress Over Time
            Text(
              tr.progressOverTime,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr.workoutDurationMinutes,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: stats.isEmpty
                  ? Center(
                      child: Text(
                        tr.completeWorkoutsToSee,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 10,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: AppColors.surface,
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) => Text(
                                '${value.toInt()}',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _generateChartData(stats),
                            isCurved: true,
                            color: AppColors.secondary,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) =>
                                  FlDotCirclePainter(
                                radius: 4,
                                color: AppColors.secondary,
                                strokeWidth: 2,
                                strokeColor: AppColors.backgroundDark,
                              ),
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.secondary.withOpacity(0.3),
                                  AppColors.secondary.withOpacity(0.0),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 32),

            // Bar Chart: Workout Types
            Text(
              tr.workoutTypes,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: workoutTypeCounts.isEmpty
                  ? Center(
                      child: Text(
                        tr.noDataYet,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : BarChart(
                      BarChartData(
                        gridData: FlGridData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final keys = workoutTypeCounts.keys.toList();
                                if (value.toInt() < keys.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      keys[value.toInt()].length > 8
                                          ? '${keys[value.toInt()].substring(0, 8)}...'
                                          : keys[value.toInt()],
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                }
                                return const Text('');
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups:
                            _buildWorkoutTypeBarGroups(workoutTypeCounts),
                      ),
                    ),
            ),
            const SizedBox(height: 32),

            // Achievement Badges
            Text(
              tr.statsAchievements,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBadge(
                  Icons.directions_run,
                  tr.firstWorkoutBadge,
                  AppColors.secondary,
                  isLocked: totalWorkouts < 1,
                ),
                _buildBadge(
                  Icons.fitness_center,
                  tr.tenWorkoutsBadge,
                  AppColors.accent,
                  isLocked: totalWorkouts < 10,
                ),
                _buildBadge(
                  Icons.local_fire_department,
                  tr.streak7Days,
                  AppColors.primaryStart,
                  isLocked: dailyStreak < 7,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBadge(
                  Icons.star,
                  tr.fiftyWorkoutsBadge,
                  Colors.amber,
                  isLocked: totalWorkouts < 50,
                ),
                _buildBadge(
                  Icons.timer,
                  tr.hundredMinutes,
                  Colors.purple,
                  isLocked: totalMinutes < 100,
                ),
                _buildBadge(
                  Icons.emoji_events,
                  tr.streak30Days,
                  Colors.orange,
                  isLocked: dailyStreak < 30,
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedStatsSection(List stats, int thisWeekMinutes) {
    // Calculate detailed stats
    int totalRounds = 0;
    for (var item in stats) {
      totalRounds += (item.roundsCompleted ?? 0) as int;
    }

    // Reaction time stats
    final reactionStats = stats.where((s) => s.reactionTimeMs != null).toList();
    final bestReaction = reactionStats.isNotEmpty
        ? reactionStats
            .map((s) => s.reactionTimeMs!)
            .reduce((a, b) => a < b ? a : b)
        : null;
    final avgReaction = reactionStats.isNotEmpty
        ? (reactionStats.map((s) => s.reactionTimeMs!).reduce((a, b) => a + b) /
                reactionStats.length)
            .round()
        : null;

    // This month stats
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final thisMonthStats = stats.where((s) => s.date.isAfter(startOfMonth));
    final thisMonthWorkouts = thisMonthStats.length;

    // Average workout duration
    int totalDuration = 0;
    for (var item in stats) {
      totalDuration += item.durationSeconds as int;
    }
    final avgDuration =
        stats.isNotEmpty ? (totalDuration / stats.length / 60).round() : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr.detailedStats,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.8,
          children: [
            _buildDetailCard(
              icon: Icons.repeat,
              label: tr.totalRounds,
              value: '$totalRounds',
              color: AppColors.secondary,
            ),
            _buildDetailCard(
              icon: Icons.timer,
              label: tr.avgDuration,
              value: '$avgDuration min',
              color: AppColors.accent,
            ),
            _buildDetailCard(
              icon: Icons.flash_on,
              label: tr.bestReaction,
              value: bestReaction != null ? '${bestReaction}ms' : '-',
              color: Colors.amber,
            ),
            _buildDetailCard(
              icon: Icons.speed,
              label: tr.avgReaction,
              value: avgReaction != null ? '${avgReaction}ms' : '-',
              color: Colors.orange,
            ),
            _buildDetailCard(
              icon: Icons.calendar_today,
              label: tr.thisWeek,
              value: '$thisWeekMinutes min',
              color: AppColors.primaryStart,
            ),
            _buildDetailCard(
              icon: Icons.calendar_month,
              label: tr.thisMonth,
              value: '$thisMonthWorkouts workout',
              color: Colors.purple,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  List<BarChartGroupData> _buildWorkoutTypeBarGroups(Map<String, int> counts) {
    final colors = [
      AppColors.secondary,
      AppColors.accent,
      AppColors.primaryStart,
      Colors.purple,
      Colors.teal
    ];
    final entries = counts.entries.toList();

    return List.generate(entries.length.clamp(0, 5), (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: entries[index].value.toDouble(),
            color: colors[index % colors.length],
            width: 20,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      );
    });
  }

  Widget _buildBadge(IconData icon, String label, Color color,
      {bool isLocked = false}) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
                color: isLocked ? AppColors.textSecondary : color, width: 2),
            color: isLocked ? Colors.transparent : color.withOpacity(0.1),
            boxShadow: isLocked
                ? []
                : [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    )
                  ],
          ),
          child: Icon(
            icon,
            color: isLocked ? AppColors.textSecondary : color,
            size: 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isLocked ? AppColors.textSecondary : color,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  List<FlSpot> _generateChartData(List stats) {
    if (stats.isEmpty) return [const FlSpot(0, 0)];

    // Take last 7 stats
    final recentStats = stats.reversed.take(7).toList().reversed.toList();

    return List.generate(recentStats.length, (i) {
      final minutes = recentStats[i].durationSeconds / 60;
      return FlSpot(i.toDouble(), minutes);
    });
  }
}
