import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stats_provider.dart';
import '../providers/workout_provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';

/// Widget that shows sync status with cloud
class SyncStatusWidget extends StatelessWidget {
  const SyncStatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StatsProvider>(
      builder: (context, stats, _) {
        return GestureDetector(
          onTap: () => _showSyncDialog(context, stats),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getBackgroundColor(stats.syncStatus),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _getIcon(stats.syncStatus),
                const SizedBox(width: 6),
                Text(
                  _getStatusText(stats),
                  style: TextStyle(
                    color: _getTextColor(stats.syncStatus),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getBackgroundColor(SyncStatus status) {
    switch (status) {
      case SyncStatus.synced:
        return Colors.green.withOpacity(0.2);
      case SyncStatus.pending:
        return Colors.orange.withOpacity(0.2);
      case SyncStatus.syncing:
        return Colors.blue.withOpacity(0.2);
      case SyncStatus.offline:
        return Colors.grey.withOpacity(0.2);
      case SyncStatus.error:
        return Colors.red.withOpacity(0.2);
    }
  }

  Color _getTextColor(SyncStatus status) {
    switch (status) {
      case SyncStatus.synced:
        return Colors.green;
      case SyncStatus.pending:
        return Colors.orange;
      case SyncStatus.syncing:
        return Colors.blue;
      case SyncStatus.offline:
        return Colors.grey;
      case SyncStatus.error:
        return Colors.red;
    }
  }

  Widget _getIcon(SyncStatus status) {
    switch (status) {
      case SyncStatus.synced:
        return const Icon(Icons.cloud_done, size: 16, color: Colors.green);
      case SyncStatus.pending:
        return const Icon(Icons.cloud_upload, size: 16, color: Colors.orange);
      case SyncStatus.syncing:
        return const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blue),
        );
      case SyncStatus.offline:
        return const Icon(Icons.cloud_off, size: 16, color: Colors.grey);
      case SyncStatus.error:
        return const Icon(Icons.cloud_off, size: 16, color: Colors.red);
    }
  }

  String _getStatusText(StatsProvider stats) {
    switch (stats.syncStatus) {
      case SyncStatus.synced:
        return 'Sincronizzato';
      case SyncStatus.pending:
        return '${stats.pendingSyncCount} da sincronizzare';
      case SyncStatus.syncing:
        return 'Sincronizzazione...';
      case SyncStatus.offline:
        return 'Offline';
      case SyncStatus.error:
        return 'Errore sync';
    }
  }

  void _showSyncDialog(BuildContext context, StatsProvider stats) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        title: Row(
          children: [
            _getIcon(stats.syncStatus),
            const SizedBox(width: 12),
            Text(
              'Stato Sincronizzazione',
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Stato', _getStatusText(stats)),
            if (stats.pendingSyncCount > 0)
              _buildInfoRow('In attesa', '${stats.pendingSyncCount} allenamenti'),
            if (stats.lastSyncTime != null)
              _buildInfoRow(
                'Ultimo sync',
                _formatDateTime(stats.lastSyncTime!),
              ),
            if (stats.lastError != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  stats.lastError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
          ],
        ),
        actions: [
          // Team sync button
          TextButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              // Sync team data
              final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              
              if (authProvider.isLoggedIn && authProvider.user?.email != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('🔄 Sincronizzazione team...')),
                );
                try {
                  final teamData = await ApiService().checkTeamInvite(authProvider.user!.email);
                  if (teamData['has_team'] == true && teamData['team_id'] != null) {
                    await workoutProvider.setTeamId(
                      teamData['team_id'] as int,
                      teamName: teamData['team_name'] as String?,
                    );
                  } else {
                    await workoutProvider.setTeamId(null);
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('✅ Team sincronizzato!'), backgroundColor: Colors.green),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('❌ Errore: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              }
            },
            icon: const Icon(Icons.group_outlined, size: 18),
            label: const Text('SYNC TEAM'),
          ),
          if (stats.syncStatus == SyncStatus.pending ||
              stats.syncStatus == SyncStatus.error ||
              stats.syncStatus == SyncStatus.offline)
            TextButton(
              onPressed: () {
                stats.syncToCloud();
                Navigator.pop(context);
              },
              child: const Text('RIPROVA SYNC'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CHIUDI'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary)),
          Text(value, style: TextStyle(color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return 'Adesso';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min fa';
    if (diff.inHours < 24) return '${diff.inHours} ore fa';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

/// Compact sync indicator for app bar
class SyncIndicator extends StatelessWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StatsProvider>(
      builder: (context, stats, _) {
        if (stats.syncStatus == SyncStatus.synced) {
          return const SizedBox.shrink();
        }

        return IconButton(
          onPressed: () => stats.syncToCloud(),
          icon: _getIcon(stats.syncStatus),
          tooltip: _getTooltip(stats.syncStatus),
        );
      },
    );
  }

  Widget _getIcon(SyncStatus status) {
    switch (status) {
      case SyncStatus.synced:
        return const Icon(Icons.cloud_done, color: Colors.green);
      case SyncStatus.pending:
        return const Icon(Icons.cloud_upload, color: Colors.orange);
      case SyncStatus.syncing:
        return const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blue),
        );
      case SyncStatus.offline:
        return const Icon(Icons.cloud_off, color: Colors.grey);
      case SyncStatus.error:
        return const Icon(Icons.sync_problem, color: Colors.red);
    }
  }

  String _getTooltip(SyncStatus status) {
    switch (status) {
      case SyncStatus.synced:
        return 'Sincronizzato';
      case SyncStatus.pending:
        return 'Tocca per sincronizzare';
      case SyncStatus.syncing:
        return 'Sincronizzazione in corso...';
      case SyncStatus.offline:
        return 'Offline - Tocca per riprovare';
      case SyncStatus.error:
        return 'Errore - Tocca per riprovare';
    }
  }
}
