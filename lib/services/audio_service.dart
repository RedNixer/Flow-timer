import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

enum SoundType { defaultSound, bell, whistle }
enum VibrationIntensity { off, light, medium, strong }

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _hasVibrator = false;
  
  // Settings
  bool _isMuted = false;
  double _volume = 0.7;
  SoundType _soundType = SoundType.defaultSound;
  bool _voiceCountdown = false;
  VibrationIntensity _vibrationIntensity = VibrationIntensity.medium;

  // Getters
  bool get isMuted => _isMuted;
  double get volume => _volume;
  SoundType get soundType => _soundType;
  bool get voiceCountdown => _voiceCountdown;
  VibrationIntensity get vibrationIntensity => _vibrationIntensity;

  Future<void> init() async {
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      try {
        _hasVibrator = await Vibration.hasVibrator() ?? false;
      } catch (e) {
        debugPrint('Vibration check failed (may not be supported): $e');
        _hasVibrator = false;
      }
      debugPrint('Device has vibrator: $_hasVibrator');
      await loadSettings();
    } catch (e) {
      debugPrint('Error initializing audio: $e');
    }
  }

  // Load settings from SharedPreferences
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isMuted = prefs.getBool('audio_muted') ?? false;
      _volume = prefs.getDouble('audio_volume') ?? 0.7;
      _soundType = SoundType.values[prefs.getInt('sound_type') ?? 0];
      _voiceCountdown = prefs.getBool('voice_countdown') ?? false;
      _vibrationIntensity = VibrationIntensity.values[prefs.getInt('vibration_intensity') ?? 2];
    } catch (e) {
      debugPrint('Error loading audio settings: $e');
    }
  }

  // Save settings to SharedPreferences
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('audio_muted', _isMuted);
      await prefs.setDouble('audio_volume', _volume);
      await prefs.setInt('sound_type', _soundType.index);
      await prefs.setBool('voice_countdown', _voiceCountdown);
      await prefs.setInt('vibration_intensity', _vibrationIntensity.index);
    } catch (e) {
      debugPrint('Error saving audio settings: $e');
    }
  }

  // Setters with persistence
  void setMuted(bool muted) {
    _isMuted = muted;
    _saveSettings();
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
    _saveSettings();
  }

  void setSoundType(SoundType type) {
    _soundType = type;
    _saveSettings();
  }

  void setVoiceCountdown(bool enabled) {
    _voiceCountdown = enabled;
    _saveSettings();
  }

  void setVibrationIntensity(VibrationIntensity intensity) {
    _vibrationIntensity = intensity;
    _saveSettings();
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    _saveSettings();
  }

  // Vibration with proper duration based on intensity
  Future<void> _vibrate() async {
    if (!_hasVibrator) return;
    
    try {
      switch (_vibrationIntensity) {
        case VibrationIntensity.off:
          break;
        case VibrationIntensity.light:
          await Vibration.vibrate(duration: 50, amplitude: 64);
          break;
        case VibrationIntensity.medium:
          await Vibration.vibrate(duration: 100, amplitude: 128);
          break;
        case VibrationIntensity.strong:
          await Vibration.vibrate(duration: 200, amplitude: 255);
          break;
      }
    } catch (e) {
      debugPrint('Vibration error: $e');
    }
  }

  // Play sound from assets
  Future<void> _playAsset(String assetPath) async {
    if (_isMuted) return;
    try {
      await _player.stop();
      debugPrint('Playing: $assetPath at volume ${_volume}');
      await _player.play(AssetSource(assetPath), volume: _volume);
    } catch (e) {
      debugPrint('Error playing $assetPath: $e');
    }
  }

  // Round start - "LAVORA!"
  Future<void> playRoundStart() async {
    await _vibrate();
    await _playAsset('sounds/lavora.mp3');
  }

  // Round end - "RIPOSA!"
  Future<void> playRoundEnd() async {
    await _vibrate();
    await _playAsset('sounds/riposa.mp3');
  }

  // Countdown beep
  Future<void> playCountdownBeep() async {
    if (_vibrationIntensity != VibrationIntensity.off && _hasVibrator) {
      try {
        await Vibration.vibrate(duration: 30, amplitude: 100);
      } catch (e) {
        debugPrint('Vibration error: $e');
      }
    }
    await _playAsset('sounds/start_default.mp3');
  }

  // Voice countdown - plays "FIGHT!" at the end
  Future<void> playVoiceCountdown(int number) async {
    if (_isMuted) return;
    
    if (number == 0 && _voiceCountdown) {
      // Play FIGHT! sound
      await _vibrate();
      await _playAsset('sounds/fight.mp3');
    } else {
      // Just beep for 3, 2, 1
      if (_hasVibrator) {
        try {
          await Vibration.vibrate(duration: 50, amplitude: 128);
        } catch (e) {
          debugPrint('Vibration error: $e');
        }
      }
    }
  }

  // Reaction game sounds
  Future<void> playReactionSuccess() async {
    await _vibrate();
    await _playAsset('sounds/lavora.mp3');
  }

  Future<void> playReactionFail() async {
    await _vibrate();
    await _playAsset('sounds/riposa.mp3');
  }

  // Simple vibrations
  Future<void> vibrateShort() async {
    if (_vibrationIntensity != VibrationIntensity.off && _hasVibrator) {
      try {
        await Vibration.vibrate(duration: 30);
      } catch (e) {
        debugPrint('Vibration error: $e');
      }
    }
  }

  Future<void> vibrateLong() async {
    await _vibrate();
  }

  // Test current sound
  Future<void> testSound() async {
    debugPrint('Testing sound: $_soundType');
    try {
      await _player.stop();
      // Play start_default as test sound
      await _player.play(AssetSource('sounds/start_default.mp3'), volume: _volume);
    } catch (e) {
      debugPrint('Error testing sound: $e');
    }
  }

  // Test vibration
  Future<void> testVibration(VibrationIntensity intensity) async {
    debugPrint('Testing vibration: $intensity, hasVibrator: $_hasVibrator');
    if (!_hasVibrator) {
      debugPrint('No vibrator available!');
      return;
    }
    
    try {
      switch (intensity) {
        case VibrationIntensity.off:
          break;
        case VibrationIntensity.light:
          await Vibration.vibrate(duration: 50, amplitude: 64);
          break;
        case VibrationIntensity.medium:
          await Vibration.vibrate(duration: 100, amplitude: 128);
          break;
        case VibrationIntensity.strong:
          await Vibration.vibrate(duration: 300, amplitude: 255);
          break;
      }
    } catch (e) {
      debugPrint('Test vibration error: $e');
    }
  }

  void dispose() {
    _player.dispose();
  }
}
