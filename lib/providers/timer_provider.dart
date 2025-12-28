import 'dart:async';
import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../services/audio_service.dart';
import '../services/notification_service.dart';

enum TimerPhase {
  exercise,
  rest,
  cycleRest,
  finished,
}

class TimerProvider with ChangeNotifier, WidgetsBindingObserver {
  // Configuration
  int _exerciseTime = 60;
  int _restTime = 20;
  int _rounds = 3;
  int _cycles = 2;
  int _cycleRestTime = 60;

  // State
  int _currentRound = 1;
  int _currentCycle = 1;
  int _timeLeft = 60;
  bool _isRunning = false;
  TimerPhase _phase = TimerPhase.exercise;
  bool _isInBackground = false;

  Timer? _timer;
  final AudioService _audioService = AudioService();
  final NotificationService _notificationService = NotificationService();

  TimerProvider() {
    WidgetsBinding.instance.addObserver(this);
  }

  // Getters - Configuration
  int get exerciseTime => _exerciseTime;
  int get restTime => _restTime;
  int get rounds => _rounds;
  int get cycles => _cycles;
  int get cycleRestTime => _cycleRestTime;

  // Getters - State
  int get currentRound => _currentRound;
  int get currentCycle => _currentCycle;
  int get timeLeft => _timeLeft;
  bool get isRunning => _isRunning;
  TimerPhase get phase => _phase;
  
  bool get isFinished => _phase == TimerPhase.finished;
  bool get isResting => _phase == TimerPhase.rest;
  bool get isCycleRest => _phase == TimerPhase.cycleRest;

  // Legacy getters
  int get roundDuration => _exerciseTime;
  int get restDuration => _restTime;
  int get totalRounds => _rounds;

  // Lifecycle observer - detect when app goes to background
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // App went to background
      _isInBackground = true;
      if (_isRunning) {
        _updateNotification();
      }
    } else if (state == AppLifecycleState.resumed) {
      // App came back to foreground
      _isInBackground = false;
      _notificationService.cancelTimerNotification();
    }
  }

  // Configuration methods
  void setExerciseTime(int seconds) {
    _exerciseTime = seconds.clamp(10, 300);
    if (!_isRunning && _phase == TimerPhase.exercise) {
      _timeLeft = _exerciseTime;
    }
    notifyListeners();
  }

  void setRestTime(int seconds) {
    _restTime = seconds.clamp(5, 120);
    notifyListeners();
  }

  void setRounds(int value) {
    _rounds = value.clamp(1, 20);
    notifyListeners();
  }

  void setCycles(int value) {
    _cycles = value.clamp(1, 10);
    notifyListeners();
  }

  void setCycleRestTime(int seconds) {
    _cycleRestTime = seconds.clamp(10, 180);
    notifyListeners();
  }

  void configure({
    required int exerciseTime,
    required int restTime,
    required int rounds,
    required int cycles,
    required int cycleRestTime,
  }) {
    _exerciseTime = exerciseTime.clamp(10, 300);
    _restTime = restTime.clamp(5, 120);
    _rounds = rounds.clamp(1, 20);
    _cycles = cycles.clamp(1, 10);
    _cycleRestTime = cycleRestTime.clamp(10, 180);
    resetTimer();
  }

  void configureFromWorkout(Workout workout) {
    _exerciseTime = workout.roundDuration;
    _restTime = workout.restDuration;
    _rounds = workout.totalRounds;
    _cycles = 1;
    _cycleRestTime = 60;
    resetTimer();
  }

  void setRoundDuration(int seconds) => setExerciseTime(seconds);
  void setRestDuration(int seconds) => setRestTime(seconds);
  void setTotalRounds(int value) => setRounds(value);

  String get phaseName {
    switch (_phase) {
      case TimerPhase.exercise:
        return 'LAVORA';
      case TimerPhase.rest:
        return 'RIPOSO';
      case TimerPhase.cycleRest:
        return 'PAUSA CICLO';
      case TimerPhase.finished:
        return 'FINITO';
    }
  }

  // Update notification only when in background
  void _updateNotification() {
    if (_isInBackground && _isRunning) {
      _notificationService.updateTimerNotification(
        phase: phaseName,
        timeLeft: formatDuration(_timeLeft),
        currentRound: _currentRound,
        totalRounds: _rounds,
      );
    }
  }

  void startTimer() {
    if (_phase == TimerPhase.finished) {
      resetTimer();
    }
    _isRunning = true;
    
    if (_phase == TimerPhase.exercise) {
      _audioService.playRoundStart();
    } else {
      _audioService.playRoundEnd();
    }
    
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        _timeLeft--;
        
        if (_timeLeft <= 2 && _timeLeft > 0) {
          _audioService.playCountdownBeep();
        }
        
        // Update notification every second when in background
        if (_isInBackground) {
          _updateNotification();
        }
        
        notifyListeners();
      } else {
        _handlePhaseChange();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    _isRunning = false;
    if (_isInBackground) {
      _notificationService.showTimerNotification(
        title: '⏸️ Timer in pausa',
        body: '$phaseName - ${formatDuration(_timeLeft)} • Tocca per tornare',
        isRunning: false,
      );
    }
    notifyListeners();
  }

  void resetTimer() {
    _timer?.cancel();
    _isRunning = false;
    _phase = TimerPhase.exercise;
    _currentRound = 1;
    _currentCycle = 1;
    _timeLeft = _exerciseTime;
    _notificationService.cancelTimerNotification();
    notifyListeners();
  }

  void _handlePhaseChange() {
    switch (_phase) {
      case TimerPhase.exercise:
        _audioService.playRoundEnd();
        
        if (_currentRound < _rounds) {
          _phase = TimerPhase.rest;
          _timeLeft = _restTime;
        } else if (_currentCycle < _cycles) {
          _phase = TimerPhase.cycleRest;
          _timeLeft = _cycleRestTime;
        } else {
          _finishWorkout();
        }
        break;
        
      case TimerPhase.rest:
        _currentRound++;
        _phase = TimerPhase.exercise;
        _timeLeft = _exerciseTime;
        _audioService.playRoundStart();
        break;
        
      case TimerPhase.cycleRest:
        _currentCycle++;
        _currentRound = 1;
        _phase = TimerPhase.exercise;
        _timeLeft = _exerciseTime;
        _audioService.playRoundStart();
        break;
        
      case TimerPhase.finished:
        break;
    }
    if (_isInBackground) {
      _updateNotification();
    }
    notifyListeners();
  }

  void _finishWorkout() {
    _timer?.cancel();
    _isRunning = false;
    _phase = TimerPhase.finished;
    _timeLeft = 0;
    _audioService.playRoundEnd();
    _notificationService.cancelTimerNotification();
  }

  int get totalDuration {
    final exerciseTotal = _exerciseTime * _rounds * _cycles;
    final restTotal = _restTime * (_rounds - 1) * _cycles;
    final cycleRestTotal = _cycleRestTime * (_cycles - 1);
    return exerciseTotal + restTotal + cycleRestTotal;
  }

  String formatDuration(int seconds) {
    final minutes = (seconds / 60).floor();
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }
}
