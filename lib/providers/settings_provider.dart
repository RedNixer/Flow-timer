import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_localizations.dart';

enum FontSizeOption { small, normal, large }
enum AppLanguage { italian, english }

/// Definizione di un tema app
class AppThemeConfig {
  final String id;
  final String name;
  final String emoji;
  final Color primaryStart;
  final Color primaryEnd;
  final Color secondary;
  final Color accent;
  final bool isPremium;

  const AppThemeConfig({
    required this.id,
    required this.name,
    required this.emoji,
    required this.primaryStart,
    required this.primaryEnd,
    required this.secondary,
    required this.accent,
    this.isPremium = false,
  });

  LinearGradient get primaryGradient => LinearGradient(
    colors: [primaryStart, primaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Lista dei temi disponibili
class AppThemes {
  static const List<AppThemeConfig> all = [
    // FREE Theme
    AppThemeConfig(
      id: 'inferno',
      name: 'Inferno',
      emoji: '🔥',
      primaryStart: Color(0xFFFF6B35),
      primaryEnd: Color(0xFFFF4444),
      secondary: Color(0xFF00D9FF),
      accent: Color(0xFF00FF87),
      isPremium: false,
    ),
    // PREMIUM Themes
    AppThemeConfig(
      id: 'ocean',
      name: 'Ocean Blue',
      emoji: '🌊',
      primaryStart: Color(0xFF0095FF),
      primaryEnd: Color(0xFF00D4FF),
      secondary: Color(0xFFFF6B35),
      accent: Color(0xFF00FF87),
      isPremium: true,
    ),
    AppThemeConfig(
      id: 'forest',
      name: 'Forest',
      emoji: '🌿',
      primaryStart: Color(0xFF00C853),
      primaryEnd: Color(0xFF00E5A0),
      secondary: Color(0xFFFFD600),
      accent: Color(0xFF00D9FF),
      isPremium: true,
    ),
    AppThemeConfig(
      id: 'midnight',
      name: 'Midnight',
      emoji: '💜',
      primaryStart: Color(0xFF9C27B0),
      primaryEnd: Color(0xFFE040FB),
      secondary: Color(0xFF00D9FF),
      accent: Color(0xFFFF4081),
      isPremium: true,
    ),
    AppThemeConfig(
      id: 'monochrome',
      name: 'Pure Dark',
      emoji: '⚫',
      primaryStart: Color(0xFFFFFFFF),
      primaryEnd: Color(0xFFCCCCCC),
      secondary: Color(0xFF888888),
      accent: Color(0xFFFFFFFF),
      isPremium: true,
    ),
  ];

  static AppThemeConfig getById(String id) {
    return all.firstWhere((t) => t.id == id, orElse: () => all[0]);
  }

  static AppThemeConfig getByIndex(int index) {
    if (index >= 0 && index < all.length) return all[index];
    return all[0];
  }
}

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

  // Current theme config
  AppThemeConfig get currentTheme => AppThemes.getByIndex(_selectedTheme);

  // All themes
  List<AppThemeConfig> get allThemes => AppThemes.all;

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

  // Theme colors - backwards compatibility
  Color get primaryColor => currentTheme.primaryStart;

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
