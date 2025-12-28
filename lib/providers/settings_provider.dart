import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_localizations.dart';

enum FontSizeOption { small, normal, large }
enum AppLanguage { italian, english }

class SettingsProvider with ChangeNotifier {
  static final SettingsProvider _instance = SettingsProvider._internal();
  factory SettingsProvider() => _instance;
  SettingsProvider._internal();

  FontSizeOption _fontSize = FontSizeOption.normal;
  int _selectedTheme = 0;
  bool _keepScreenOn = true;
  AppLanguage _language = AppLanguage.italian;

  // Getters
  FontSizeOption get fontSize => _fontSize;
  int get selectedTheme => _selectedTheme;
  bool get keepScreenOn => _keepScreenOn;
  AppLanguage get language => _language;

  // Language name for display
  String get languageName {
    switch (_language) {
      case AppLanguage.italian:
        return 'Italiano';
      case AppLanguage.english:
        return 'English';
    }
  }

  // Font size multiplier for timer
  double get timerFontSize {
    switch (_fontSize) {
      case FontSizeOption.small:
        return 80.0;
      case FontSizeOption.normal:
        return 120.0;
      case FontSizeOption.large:
        return 160.0;
    }
  }

  // Font size multiplier for labels
  double get labelFontSize {
    switch (_fontSize) {
      case FontSizeOption.small:
        return 14.0;
      case FontSizeOption.normal:
        return 18.0;
      case FontSizeOption.large:
        return 24.0;
    }
  }

  // Theme colors
  Color get primaryColor {
    switch (_selectedTheme) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      case 3:
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Future<void> init() async {
    await loadSettings();
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _fontSize = FontSizeOption.values[prefs.getInt('font_size') ?? 1];
      _selectedTheme = prefs.getInt('selected_theme') ?? 0;
      _keepScreenOn = prefs.getBool('keep_screen_on') ?? true;
      _language = AppLanguage.values[prefs.getInt('language') ?? 0];
      tr.setLanguage(_language.index); // Initialize translations
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('font_size', _fontSize.index);
      await prefs.setInt('selected_theme', _selectedTheme);
      await prefs.setBool('keep_screen_on', _keepScreenOn);
      await prefs.setInt('language', _language.index);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  void setLanguage(AppLanguage lang) {
    _language = lang;
    tr.setLanguage(lang.index); // Sync translations
    _saveSettings();
    notifyListeners();
  }

  void setFontSize(FontSizeOption size) {
    _fontSize = size;
    _saveSettings();
    notifyListeners();
  }

  void setTheme(int themeIndex) {
    _selectedTheme = themeIndex;
    _saveSettings();
    notifyListeners();
  }

  void setKeepScreenOn(bool value) {
    _keepScreenOn = value;
    _saveSettings();
    notifyListeners();
  }
}
