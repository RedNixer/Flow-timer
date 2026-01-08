import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';

class WorkoutProvider with ChangeNotifier {
  List<Workout> _customWorkouts = [];
  List<Workout> _teamWorkouts = [];
  bool _isLoading = true;
  Map<String, DateTime> _unlockedWorkouts = {}; // workout_id -> expiration time
  int? _teamId;
  String? _teamName;

  WorkoutProvider() {
    _loadWorkouts();
    _loadUnlockedWorkouts();
    _loadTeamId();
  }

  // Getters
  bool get isLoading => _isLoading;

  List<Workout> get defaultWorkouts => Workout.defaultWorkouts;

  List<Workout> get customWorkouts => _customWorkouts;

  List<Workout> get teamWorkouts => _teamWorkouts;

  int? get teamId => _teamId;
  String? get teamName => _teamName;
  bool get hasTeam => _teamId != null && _teamId! > 0;

  // Team workouts appear first, then default, then custom
  List<Workout> get workouts =>
      [..._teamWorkouts, ...Workout.defaultWorkouts, ..._customWorkouts];

  // Check if a workout is unlocked (either not premium, or temporarily unlocked)
  bool isWorkoutUnlocked(Workout workout) {
    if (!workout.isPremium) return true; // Free workouts always unlocked

    final expiration = _unlockedWorkouts[workout.id];
    if (expiration == null) return false;

    // Check if still valid
    if (DateTime.now().isAfter(expiration)) {
      // Expired, remove it
      _unlockedWorkouts.remove(workout.id);
      _saveUnlockedWorkouts();
      return false;
    }
    return true;
  }

  // Get unlock expiration time for a workout
  DateTime? getUnlockExpiration(String workoutId) {
    return _unlockedWorkouts[workoutId];
  }

  // Unlock a workout for 24 hours
  Future<void> unlockWorkout(String workoutId) async {
    final expiration = DateTime.now().add(const Duration(hours: 24));
    _unlockedWorkouts[workoutId] = expiration;
    await _saveUnlockedWorkouts();
    notifyListeners();
  }

  // Load unlocked workouts from storage
  Future<void> _loadUnlockedWorkouts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString('unlocked_workouts');
      if (data != null) {
        final Map<String, dynamic> decoded = jsonDecode(data);
        _unlockedWorkouts = decoded.map(
          (key, value) => MapEntry(key, DateTime.parse(value as String)),
        );
        // Clean expired entries
        _cleanExpiredUnlocks();
      }
    } catch (e) {
      debugPrint('Error loading unlocked workouts: $e');
    }
  }

  // Save unlocked workouts to storage
  Future<void> _saveUnlockedWorkouts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _unlockedWorkouts.map(
        (key, value) => MapEntry(key, value.toIso8601String()),
      );
      await prefs.setString('unlocked_workouts', jsonEncode(data));
    } catch (e) {
      debugPrint('Error saving unlocked workouts: $e');
    }
  }

  // Remove expired unlocks
  void _cleanExpiredUnlocks() {
    final now = DateTime.now();
    _unlockedWorkouts.removeWhere((_, expiration) => now.isAfter(expiration));
    _saveUnlockedWorkouts();
  }

  // Load team ID from storage
  Future<void> _loadTeamId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _teamId = prefs.getInt('user_team_id');
      _teamName = prefs.getString('user_team_name');
      if (_teamId != null) {
        // If teamName is missing, fetch it from API
        if (_teamName == null) {
          final teamInfo = await ApiService().getTeamInfo(_teamId!);
          if (teamInfo != null) {
            _teamName = teamInfo['name'];
            if (_teamName != null) {
              await prefs.setString('user_team_name', _teamName!);
            }
          }
        }
        await _loadTeamWorkouts();
      }
    } catch (e) {
      debugPrint('Error loading team ID: $e');
    }
  }

  // Set team ID and load workouts
  Future<void> setTeamId(int? teamId, {String? teamName}) async {
    _teamId = teamId;
    _teamName = teamName;
    final prefs = await SharedPreferences.getInstance();
    if (teamId != null) {
      await prefs.setInt('user_team_id', teamId);
      if (teamName != null) {
        await prefs.setString('user_team_name', teamName);
      }
      await _loadTeamWorkouts();
    } else {
      await prefs.remove('user_team_id');
      await prefs.remove('user_team_name');
      _teamWorkouts = [];
      notifyListeners();
    }
  }

  // Load team workouts from API
  Future<void> _loadTeamWorkouts() async {
    if (_teamId == null) return;

    try {
      // Get JWT token to identify user for personal workouts
      final token = await SecureStorageService.getAuthToken();
      final workoutsData =
          await ApiService().getTeamWorkouts(_teamId!, token: token);

      _teamWorkouts = workoutsData
          .map((data) => Workout(
                id: 'team_${data['id']}',
                title: '🏆 ${data['title']}',
                description: data['description'] ?? '',
                type: _parseWorkoutType(data['workout_type']),
                roundDuration: data['round_duration'] ?? 60,
                restDuration: data['rest_duration'] ?? 30,
                totalRounds: data['total_rounds'] ?? 3,
                instructions: data['instructions'],
                isPremium:
                    false, // Team workouts are always unlocked for team members
              ))
          .toList();

      notifyListeners();
    } on ApiException catch (e) {
      if (e.errorCode == 'team_removed') {
        // User was removed from team - clear local team data
        debugPrint('User removed from team, clearing team data');
        await setTeamId(null);
      }
    } catch (e) {
      debugPrint('Error loading team workouts: $e');
    }
  }

  WorkoutType _parseWorkoutType(String? type) {
    switch (type) {
      case 'hiit':
        return WorkoutType.hiit;
      case 'cardio':
        return WorkoutType.cardio;
      case 'strength':
        return WorkoutType.strength;
      case 'combat':
        return WorkoutType.combat;
      case 'tabata':
        return WorkoutType.tabata;
      case 'custom':
        return WorkoutType.custom;
      default:
        return WorkoutType.hiit;
    }
  }

  // Filter workouts by type
  List<Workout> getWorkoutsByType(WorkoutType? type) {
    if (type == null) return workouts;
    return workouts.where((w) => w.type == type).toList();
  }

  // Get workout by ID
  Workout? getWorkoutById(String id) {
    try {
      return workouts.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }

  // Load custom workouts from storage
  Future<void> _loadWorkouts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final workoutsJson = prefs.getStringList('custom_workouts') ?? [];

      _customWorkouts = workoutsJson
          .map((json) => _workoutFromJson(jsonDecode(json)))
          .whereType<Workout>()
          .toList();
    } catch (e) {
      debugPrint('Error loading workouts: $e');
      _customWorkouts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save custom workouts to storage
  Future<void> _saveWorkouts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final workoutsJson =
          _customWorkouts.map((w) => jsonEncode(_workoutToJson(w))).toList();

      await prefs.setStringList('custom_workouts', workoutsJson);
    } catch (e) {
      debugPrint('Error saving workouts: $e');
    }
  }

  // Free users limit
  static const int maxFreeWorkouts = 3;

  // Check if user can add more workouts (for free users)
  bool canAddWorkout(bool isPremium) {
    if (isPremium) return true;
    return _customWorkouts.length < maxFreeWorkouts;
  }

  // Get remaining slots for free users
  int getRemainingSlots(bool isPremium) {
    if (isPremium) return -1; // Unlimited
    return maxFreeWorkouts - _customWorkouts.length;
  }

  // Add custom workout (with limit check)
  Future<bool> addWorkout(Workout workout, {bool isPremium = false}) async {
    if (!canAddWorkout(isPremium)) {
      return false; // Limit reached
    }
    _customWorkouts.add(workout);
    notifyListeners();
    await _saveWorkouts();
    return true;
  }

  // Remove custom workout
  Future<void> removeWorkout(String id) async {
    _customWorkouts.removeWhere((w) => w.id == id);
    notifyListeners();
    await _saveWorkouts();
  }

  // Update custom workout
  Future<void> updateWorkout(Workout workout) async {
    final index = _customWorkouts.indexWhere((w) => w.id == workout.id);
    if (index != -1) {
      _customWorkouts[index] = workout;
      notifyListeners();
      await _saveWorkouts();
    }
  }

  // Create new workout
  Workout createWorkout({
    required String title,
    required String description,
    required WorkoutType type,
    required int roundDuration,
    required int restDuration,
    required int totalRounds,
    bool isInteractive = false,
  }) {
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    return Workout(
      id: id,
      title: title,
      description: description,
      type: type,
      roundDuration: roundDuration,
      restDuration: restDuration,
      totalRounds: totalRounds,
      isInteractive: isInteractive,
    );
  }

  // JSON serialization helpers
  Map<String, dynamic> _workoutToJson(Workout w) => {
        'id': w.id,
        'title': w.title,
        'description': w.description,
        'type': w.type.index,
        'roundDuration': w.roundDuration,
        'restDuration': w.restDuration,
        'totalRounds': w.totalRounds,
        'isInteractive': w.isInteractive,
      };

  Workout? _workoutFromJson(Map<String, dynamic> json) {
    try {
      return Workout(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        type: WorkoutType.values[json['type']],
        roundDuration: json['roundDuration'],
        restDuration: json['restDuration'],
        totalRounds: json['totalRounds'],
        isInteractive: json['isInteractive'] ?? false,
      );
    } catch (e) {
      debugPrint('Error parsing workout: $e');
      return null;
    }
  }
}
