import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/stat.dart';
import '../services/api_service.dart';

/// Sync status enum
enum SyncStatus {
  synced,      // All data synced with cloud
  pending,     // Data pending to sync
  syncing,     // Currently syncing
  offline,     // No connection
  error,       // Sync failed
}

class StatsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Stat> _stats = [];
  List<Stat> _pendingSync = [];  // Stats waiting to be synced
  int _streak = 0;
  bool _isLoading = true;
  SyncStatus _syncStatus = SyncStatus.synced;
  String? _lastError;
  DateTime? _lastSyncTime;
  String? _authToken;

  // Getters
  List<Stat> get stats => _stats;
  int get streak => _streak;
  bool get isLoading => _isLoading;
  SyncStatus get syncStatus => _syncStatus;
  String? get lastError => _lastError;
  DateTime? get lastSyncTime => _lastSyncTime;
  int get pendingSyncCount => _pendingSync.length;
  bool get hasPendingSync => _pendingSync.isNotEmpty;

  // Aggregate metrics
  int get totalWorkouts => _stats.length;
  int get totalMinutes => _stats.fold(0, (sum, s) => sum + (s.durationSeconds ~/ 60));
  int get totalRounds => _stats.fold(0, (sum, s) => sum + (s.roundsCompleted ?? 0));
  
  int? get bestReactionTime {
    final reactionStats = _stats.where((s) => s.reactionTimeMs != null).toList();
    if (reactionStats.isEmpty) return null;
    return reactionStats.map((s) => s.reactionTimeMs!).reduce((a, b) => a < b ? a : b);
  }
  
  double? get averageReactionTime {
    final reactionStats = _stats.where((s) => s.reactionTimeMs != null).toList();
    if (reactionStats.isEmpty) return null;
    final total = reactionStats.fold(0, (sum, s) => sum + s.reactionTimeMs!);
    return total / reactionStats.length;
  }
  
  Map<String, int> get workoutTypeCounts {
    final counts = <String, int>{};
    for (var stat in _stats) {
      counts[stat.workoutType] = (counts[stat.workoutType] ?? 0) + 1;
    }
    return counts;
  }
  
  List<Stat> get lastWeekStats {
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    return _stats.where((s) => s.date.isAfter(weekAgo)).toList();
  }
  
  List<Stat> get lastMonthStats {
    final monthAgo = DateTime.now().subtract(const Duration(days: 30));
    return _stats.where((s) => s.date.isAfter(monthAgo)).toList();
  }

  StatsProvider() {
    _loadStats();
  }

  /// Set auth token for cloud sync
  void setAuthToken(String? token) {
    _authToken = token;
    if (token != null && _pendingSync.isNotEmpty) {
      // Try to sync pending stats when token becomes available
      syncToCloud();
    }
  }

  /// Load stats from local storage (offline-first)
  Future<void> _loadStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load main stats
      final statsString = prefs.getStringList('stats') ?? [];
      _stats = statsString
          .map((s) => Stat.fromJson(json.decode(s)))
          .toList();
      
      // Load pending sync queue
      final pendingString = prefs.getStringList('pending_sync') ?? [];
      _pendingSync = pendingString
          .map((s) => Stat.fromJson(json.decode(s)))
          .toList();
      
      // Load last sync time
      final lastSyncMs = prefs.getInt('last_sync_time');
      if (lastSyncMs != null) {
        _lastSyncTime = DateTime.fromMillisecondsSinceEpoch(lastSyncMs);
      }
      
      _calculateStreak();
      
      if (_pendingSync.isNotEmpty) {
        _syncStatus = SyncStatus.pending;
      }
    } catch (e) {
      debugPrint('Error loading stats: $e');
      _stats = [];
      _pendingSync = [];
      _streak = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Save stats to local storage
  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save main stats
      final statsString = _stats.map((s) => json.encode(s.toJson())).toList();
      await prefs.setStringList('stats', statsString);
      
      // Save pending sync queue
      final pendingString = _pendingSync.map((s) => json.encode(s.toJson())).toList();
      await prefs.setStringList('pending_sync', pendingString);
      
      // Save last sync time
      if (_lastSyncTime != null) {
        await prefs.setInt('last_sync_time', _lastSyncTime!.millisecondsSinceEpoch);
      }
    } catch (e) {
      debugPrint('Error saving stats: $e');
    }
  }

  /// Add a stat - saves locally first, then queues for cloud sync
  Future<void> addStat(Stat stat) async {
    _stats.add(stat);
    _pendingSync.add(stat);  // Add to sync queue
    _syncStatus = SyncStatus.pending;
    _calculateStreak();
    notifyListeners();
    
    await _saveToLocal();
    
    // Try to sync immediately if we have a token
    if (_authToken != null) {
      await syncToCloud();
    }
  }
  
  /// Add stat from timer completion
  Future<void> addTimerStat({
    required int durationSeconds,
    required int roundsCompleted,
    String? workoutTitle,
    String workoutType = 'timer',
  }) async {
    final stat = Stat(
      date: DateTime.now(),
      durationSeconds: durationSeconds,
      workoutType: workoutType,
      roundsCompleted: roundsCompleted,
      workoutTitle: workoutTitle,
    );
    await addStat(stat);
  }
  
  /// Add stat from reaction game
  Future<void> addReactionStat({
    required int averageReactionMs,
    required int roundsCompleted,
  }) async {
    final stat = Stat(
      date: DateTime.now(),
      durationSeconds: roundsCompleted * 3,
      workoutType: 'reaction',
      reactionTimeMs: averageReactionMs,
      roundsCompleted: roundsCompleted,
      workoutTitle: 'Reaction Time',
    );
    await addStat(stat);
  }

  /// Sync pending stats to cloud
  Future<bool> syncToCloud() async {
    if (_authToken == null) {
      _syncStatus = SyncStatus.offline;
      notifyListeners();
      return false;
    }

    if (_pendingSync.isEmpty) {
      _syncStatus = SyncStatus.synced;
      notifyListeners();
      return true;
    }

    _syncStatus = SyncStatus.syncing;
    _lastError = null;
    notifyListeners();

    try {
      await _apiService.syncStats(_authToken!, _pendingSync);
      
      // Success - clear pending queue
      _pendingSync.clear();
      _syncStatus = SyncStatus.synced;
      _lastSyncTime = DateTime.now();
      
      await _saveToLocal();
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _syncStatus = SyncStatus.offline;
      _lastError = e.message;
      notifyListeners();
      return false;
    } on AuthException catch (e) {
      _syncStatus = SyncStatus.error;
      _lastError = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _syncStatus = SyncStatus.error;
      _lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Fetch stats from cloud and merge with local
  Future<bool> fetchFromCloud() async {
    if (_authToken == null) {
      return false;
    }

    try {
      final cloudStats = await _apiService.getStats(_authToken!);
      
      // Merge cloud stats with local (avoiding duplicates)
      for (var cloudStat in cloudStats) {
        final exists = _stats.any((s) => 
          s.date.difference(cloudStat.date).inSeconds.abs() < 5 &&
          s.workoutType == cloudStat.workoutType
        );
        
        if (!exists) {
          _stats.add(cloudStat);
        }
      }
      
      // Sort by date
      _stats.sort((a, b) => b.date.compareTo(a.date));
      _calculateStreak();
      
      await _saveToLocal();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error fetching from cloud: $e');
      return false;
    }
  }

  /// Full sync - push pending and fetch from cloud
  Future<void> fullSync() async {
    if (_authToken == null) return;
    
    // First push pending stats
    await syncToCloud();
    
    // Then fetch from cloud
    await fetchFromCloud();
  }

  /// Retry failed sync
  Future<void> retrySync() async {
    if (_syncStatus == SyncStatus.error || _syncStatus == SyncStatus.offline) {
      await syncToCloud();
    }
  }

  void _calculateStreak() {
    if (_stats.isEmpty) {
      _streak = 0;
      return;
    }

    _stats.sort((a, b) => b.date.compareTo(a.date));

    int currentStreak = 0;
    DateTime? lastDate;

    for (var stat in _stats) {
      final statDate = DateTime(stat.date.year, stat.date.month, stat.date.day);
      
      if (lastDate == null) {
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);
        
        final difference = todayDate.difference(statDate).inDays;
        if (difference <= 1) {
          currentStreak = 1;
          lastDate = statDate;
        } else {
          _streak = 0;
          return;
        }
      } else {
        final difference = lastDate.difference(statDate).inDays;
        if (difference == 1) {
          currentStreak++;
          lastDate = statDate;
        } else if (difference > 1) {
          break;
        }
      }
    }
    
    _streak = currentStreak;
  }
  
  /// Clear all stats
  Future<void> clearStats() async {
    _stats = [];
    _pendingSync = [];
    _streak = 0;
    _syncStatus = SyncStatus.synced;
    notifyListeners();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('stats');
      await prefs.remove('pending_sync');
      await prefs.remove('last_sync_time');
    } catch (e) {
      debugPrint('Error clearing stats: $e');
    }
  }
}
