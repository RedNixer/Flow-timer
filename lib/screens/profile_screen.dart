import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:async';
import 'dart:convert';
import '../providers/auth_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/workout_provider.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';
import '../utils/theme.dart';
import '../utils/app_localizations.dart';
import '../widgets/sync_status_widget.dart';
import '../widgets/delete_account_dialog.dart';
import 'auth/login_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final statsProvider = Provider.of<StatsProvider>(context);
    final workoutProvider = Provider.of<WorkoutProvider>(context);

    final isGuest = !authProvider.isLoggedIn;
    final isPremium = authProvider.isPremium;
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tr.profile,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isGuest) const SyncStatusWidget(),
                      const SizedBox(width: 8),
                      // Settings Button - always visible
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primaryStart.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.settings,
                              color: AppColors.primaryStart),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SettingsScreen()),
                            );
                          },
                          tooltip: tr.settings,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // User Card
              _buildUserCard(context, isGuest, isPremium, user, authProvider),
              const SizedBox(height: 24),

              // Stats Section
              _buildSectionTitle(context, tr.yourStats),
              const SizedBox(height: 12),
              _buildStatsGrid(context, statsProvider),
              const SizedBox(height: 24),

              // Workout Limits (for free users)
              if (!isPremium) ...[
                _buildSectionTitle(context, tr.accountLimits),
                const SizedBox(height: 12),
                _buildWorkoutLimits(context, workoutProvider, isPremium),
                const SizedBox(height: 24),
              ],

              // Achievements Section
              _buildSectionTitle(context, tr.achievements),
              const SizedBox(height: 12),
              _buildAchievements(context, statsProvider),
              const SizedBox(height: 24),

              // Activity Chart
              _buildSectionTitle(context, tr.weeklyActivity),
              const SizedBox(height: 12),
              _buildWeeklyActivity(context, statsProvider),
              const SizedBox(height: 24),

              // Legal Info
              _buildSectionTitle(context, tr.infoAndPrivacy),
              const SizedBox(height: 12),
              _buildLegalInfo(context),
              const SizedBox(height: 24),

              // Actions
              if (isGuest)
                _buildLoginPrompt(context)
              else
                _buildLogoutButton(context, authProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
    );
  }

  Widget _buildUserCard(BuildContext context, bool isGuest, bool isPremium,
      dynamic user, AuthProvider authProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPremium
              ? [Colors.amber.shade700, Colors.amber.shade900]
              : [AppColors.backgroundCard, AppColors.backgroundCard],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: isPremium ? Border.all(color: Colors.amber, width: 2) : null,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primaryStart, AppColors.primaryEnd],
              ),
            ),
            child: Center(
              child: Text(
                isGuest
                    ? 'G'
                    : (user?.username?.substring(0, 1).toUpperCase() ?? 'U'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isGuest ? tr.guest : (user?.username ?? 'Utente'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isGuest ? tr.loginToSync : (user?.email ?? ''),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPremium
                        ? Colors.black.withOpacity(0.3)
                        : AppColors.primaryStart.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isPremium ? '⭐ ${tr.premium}' : tr.free,
                    style: TextStyle(
                      color: isPremium ? Colors.amber : AppColors.primaryStart,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Team Badge
                if (Provider.of<WorkoutProvider>(context).hasTeam) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '🏆 ${Provider.of<WorkoutProvider>(context).teamName ?? "Team"}',
                      style: TextStyle(
                        color: AppColors.secondary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, StatsProvider stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          icon: Icons.fitness_center,
          label: tr.totalWorkouts,
          value: '${stats.totalWorkouts}',
          color: AppColors.primaryStart,
        ),
        _buildStatCard(
          icon: Icons.timer,
          label: tr.totalMinutes,
          value: '${stats.totalMinutes}',
          color: Colors.blue,
        ),
        _buildStatCard(
          icon: Icons.repeat,
          label: tr.totalRounds,
          value: '${stats.totalRounds}',
          color: Colors.green,
        ),
        _buildStatCard(
          icon: Icons.local_fire_department,
          label: tr.streak,
          value: '${stats.streak} ${tr.days}',
          color: Colors.orange,
        ),
        if (stats.bestReactionTime != null)
          _buildStatCard(
            icon: Icons.flash_on,
            label: tr.bestReaction,
            value: '${stats.bestReactionTime} ms',
            color: Colors.purple,
          ),
        if (stats.averageReactionTime != null)
          _buildStatCard(
            icon: Icons.speed,
            label: tr.avgReaction,
            value: '${stats.averageReactionTime!.toStringAsFixed(0)} ms',
            color: Colors.teal,
          ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutLimits(
      BuildContext context, WorkoutProvider workoutProvider, bool isPremium) {
    final customCount = workoutProvider.customWorkouts.length;
    const maxFree = 3;
    final remaining = maxFree - customCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.save, color: Colors.orange),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr.customCircuits,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$customCount / $maxFree ${tr.used}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: customCount / maxFree,
              backgroundColor: Colors.grey.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation(
                remaining > 0 ? Colors.orange : Colors.red,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          if (remaining <= 0)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tr.limitReached,
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              '${tr.canCreateMore} $remaining ${tr.circuits}',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // TODO: Navigate to premium screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Premium disponibile prossimamente!')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
              ),
              child: Text(tr.goToPremium),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievements(BuildContext context, StatsProvider stats) {
    final achievements = [
      {
        'icon': '🏆',
        'title': tr.firstWorkout,
        'done': stats.totalWorkouts >= 1
      },
      {
        'icon': '💪',
        'title': tr.tenWorkouts,
        'done': stats.totalWorkouts >= 10
      },
      {'icon': '🔥', 'title': tr.threeDayStreak, 'done': stats.streak >= 3},
      {
        'icon': '⚡',
        'title': tr.hundredRounds,
        'done': stats.totalRounds >= 100
      },
      {
        'icon': '⏱️',
        'title': tr.sixtyMinutes,
        'done': stats.totalMinutes >= 60
      },
      {
        'icon': '🎯',
        'title': tr.reactionUnder300,
        'done': (stats.bestReactionTime ?? 999) < 300
      },
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: achievements.map((a) {
        final done = a['done'] as bool;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: done
                ? AppColors.primaryStart.withOpacity(0.2)
                : AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color:
                  done ? AppColors.primaryStart : Colors.grey.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(a['icon'] as String, style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(
                a['title'] as String,
                style: TextStyle(
                  color: done ? Colors.white : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: done ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (done) ...[
                const SizedBox(width: 4),
                Icon(Icons.check_circle,
                    color: AppColors.primaryStart, size: 14),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeeklyActivity(BuildContext context, StatsProvider stats) {
    final now = DateTime.now();
    final weekDays = [
      tr.monday,
      tr.tuesday,
      tr.wednesday,
      tr.thursday,
      tr.friday,
      tr.saturday,
      tr.sunday
    ];

    // Count workouts per day this week
    final weekActivity = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final dayStart = DateTime(day.year, day.month, day.day);
      final dayEnd = dayStart.add(const Duration(days: 1));

      return stats.stats
          .where((s) => s.date.isAfter(dayStart) && s.date.isBefore(dayEnd))
          .length;
    });

    final maxWorkouts = weekActivity.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (i) {
          final count = weekActivity[i];
          final height = maxWorkouts > 0 ? (count / maxWorkouts) * 60 : 0.0;
          final isToday = i == 6;

          return Column(
            children: [
              Container(
                width: 30,
                height: 60,
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: 20,
                  height: height > 0 ? height : 4,
                  decoration: BoxDecoration(
                    gradient: count > 0
                        ? LinearGradient(
                            colors: [
                              AppColors.primaryStart,
                              AppColors.primaryEnd
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          )
                        : null,
                    color: count > 0 ? null : Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                weekDays[i],
                style: TextStyle(
                  color: isToday
                      ? AppColors.primaryStart
                      : AppColors.textSecondary,
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
              ),
              if (count > 0)
                Text(
                  '$count',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLoginPrompt(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryStart.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_off, color: AppColors.textSecondary, size: 48),
          const SizedBox(height: 12),
          Text(
            tr.loginToSync,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr.loginToSyncData,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
              ),
              child: Text(tr.loginOrRegister),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalInfo(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isLoggedIn = authProvider.isLoggedIn;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildLegalTile(
            context,
            icon: Icons.privacy_tip,
            title: tr.privacyPolicy,
            url: 'https://timerinfo.it/privacy.html',
          ),
          Divider(color: Colors.white.withOpacity(0.1), height: 1),
          _buildLegalTile(
            context,
            icon: Icons.description,
            title: tr.termsOfService,
            url: 'https://timerinfo.it/terms.html',
          ),
          Divider(color: Colors.white.withOpacity(0.1), height: 1),
          _buildLegalTile(
            context,
            icon: Icons.info_outline,
            title: tr.appVersion,
            subtitle: '1.0.0',
          ),
          Divider(color: Colors.white.withOpacity(0.1), height: 1),
          _buildLegalTile(
            context,
            icon: Icons.email_outlined,
            title: tr.contactUs,
            url: 'mailto:timerinfoitaly@gmail.com',
          ),
          // GDPR Features (only for logged-in users)
          if (isLoggedIn) ...[
            Divider(color: Colors.white.withOpacity(0.1), height: 1),
            ListTile(
              leading: Icon(Icons.download, color: AppColors.secondary),
              title: Text('Esporta i miei dati',
                  style: TextStyle(color: Colors.white)),
              subtitle: Text('Download JSON',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              trailing: Icon(Icons.chevron_right,
                  color: AppColors.textSecondary, size: 18),
              onTap: () => _showExportDataDialog(context),
            ),
            Divider(color: Colors.white.withOpacity(0.1), height: 1),
            ListTile(
              leading: Icon(Icons.delete_forever, color: Colors.red),
              title:
                  Text('Elimina account', style: TextStyle(color: Colors.red)),
              subtitle: Text('Azione irreversibile',
                  style: TextStyle(
                      color: Colors.red.withOpacity(0.7), fontSize: 12)),
              trailing: Icon(Icons.chevron_right, color: Colors.red, size: 18),
              onTap: () => _showDeleteAccountDialog(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLegalTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    String? url,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(title, style: TextStyle(color: Colors.white)),
      subtitle: subtitle != null
          ? Text(subtitle,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12))
          : null,
      trailing: url != null
          ? Icon(Icons.open_in_new, color: AppColors.textSecondary, size: 18)
          : null,
      onTap: url != null
          ? () async {
              final uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            }
          : null,
    );
  }

  Widget _buildLogoutButton(BuildContext context, AuthProvider authProvider) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.backgroundCard,
              title: Text('Logout', style: TextStyle(color: Colors.white)),
              content: Text(
                tr.logoutConfirm,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(tr.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text('Logout', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          );

          if (confirm == true) {
            await authProvider.logout();
            if (context.mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }
          }
        },
        icon: Icon(Icons.logout, color: Colors.red),
        label: Text('Logout', style: TextStyle(color: Colors.red)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.red.withOpacity(0.5)),
        ),
      ),
    );
  }

  // ============ GDPR METHODS ============

  void _showExportDataDialog(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final token = authProvider.token;

    if (token == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        title: Row(
          children: [
            Icon(Icons.download, color: AppColors.secondary),
            SizedBox(width: 12),
            Text('Esporta dati', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.secondary),
            SizedBox(height: 16),
            Text('Download in corso...',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );

    try {
      final apiService = ApiService();
      final data = await apiService.exportUserData(token);

      // Convert to pretty JSON
      final jsonString = JsonEncoder.withIndent('  ').convert(data);
      final fileName =
          'flow_timer_data_${DateTime.now().millisecondsSinceEpoch}.json';

      Navigator.pop(context); // Close loading

      // Share file
      await Share.share(
        jsonString,
        subject: 'I miei dati FLOW Timer',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Dati esportati con successo'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context); // Close loading

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Errore: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const DeleteAccountDialog(),
    );
  }
}
