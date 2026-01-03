import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:provider/provider.dart';
import '../services/audio_service.dart';
import '../providers/settings_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../utils/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AudioService _audioService = AudioService();
  final SettingsProvider _settingsProvider = SettingsProvider();

  // Audio Settings
  late double _volume;
  late bool _audioEnabled;
  late bool _voiceCountdown;
  late int _selectedSound;

  // Feedback Settings
  late int _vibrationIntensity;

  // Appearance - now from SettingsProvider
  int get _selectedTheme => _settingsProvider.selectedTheme;
  bool get _keepScreenOn => _settingsProvider.keepScreenOn;
  int get _fontSize => _settingsProvider.fontSize.index;

  final List<String> _soundNames = ['Default', 'Bell', 'Whistle'];
  final List<String> _vibrationNames = ['Off', 'Light', 'Medium', 'Strong'];
  final List<String> _fontSizeNames = ['Piccolo', 'Normale', 'Grande'];
  final List<Map<String, dynamic>> _languages = [
    {'code': AppLanguage.italian, 'name': 'Italiano', 'flag': '🇮🇹'},
    {'code': AppLanguage.english, 'name': 'English', 'flag': '🇬🇧'},
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    _audioEnabled = !_audioService.isMuted;
    _volume = _audioService.volume;
    _selectedSound = _audioService.soundType.index;
    _voiceCountdown = _audioService.voiceCountdown;
    _vibrationIntensity = _audioService.vibrationIntensity.index;

    if (_keepScreenOn) {
      WakelockPlus.enable();
    }
  }

  void _testVibration() {
    _audioService.testVibration(VibrationIntensity.values[_vibrationIntensity]);
  }

  void _showPremiumThemeDialog(BuildContext context, AppThemeConfig theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: theme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              '${theme.emoji} ${theme.name}',
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Questo tema è disponibile solo per utenti Premium!',
              style: TextStyle(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: theme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    'Passa a Premium',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Chiudi',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),

                // Header
                const SizedBox(height: 20),
                Text(
                  tr.settings,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr.customizeExperience,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 32),

                // Audio & Feedback Section
                _SectionHeader(
                  icon: Icons.volume_up,
                  title: tr.audioFeedback,
                  color: AppColors.primaryStart,
                ),
                const SizedBox(height: 16),

                // Audio Toggle
                _SettingTile(
                  icon: Icons.music_note,
                  iconColor: AppColors.primaryStart,
                  title: tr.sounds,
                  subtitle: _audioEnabled ? tr.active : tr.disabled,
                  trailing: Switch(
                    value: _audioEnabled,
                    onChanged: (value) {
                      setState(() => _audioEnabled = value);
                      _audioService.setMuted(!value);
                    },
                    activeTrackColor: AppColors.accent,
                    thumbColor: const WidgetStatePropertyAll(Colors.white),
                  ),
                ),

                // Volume Slider
                if (_audioEnabled)
                  _SettingTile(
                    icon: Icons.volume_down,
                    iconColor: AppColors.primaryStart,
                    title: tr.volume,
                    subtitle: '${(_volume * 100).round()}%',
                    trailing: SizedBox(
                      width: 150,
                      child: SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: AppColors.primaryStart,
                          inactiveTrackColor:
                              AppColors.primaryStart.withValues(alpha: 0.2),
                          thumbColor: AppColors.primaryStart,
                          trackHeight: 4,
                        ),
                        child: Slider(
                          value: _volume,
                          onChanged: (value) {
                            setState(() => _volume = value);
                            _audioService.setVolume(value);
                          },
                          onChangeEnd: (value) {
                            // Test sound when slider released
                            _audioService.testSound();
                          },
                        ),
                      ),
                    ),
                  ),

                // Sound Selection
                if (_audioEnabled)
                  _SettingTile(
                    icon: Icons.audiotrack,
                    iconColor: AppColors.primaryStart,
                    title: tr.soundType,
                    subtitle: _soundNames[_selectedSound],
                    trailing: _SegmentedSelector(
                      options: _soundNames,
                      selectedIndex: _selectedSound,
                      color: AppColors.primaryStart,
                      onChanged: (index) {
                        setState(() => _selectedSound = index);
                        _audioService.setSoundType(SoundType.values[index]);
                        _audioService.testSound();
                      },
                    ),
                  ),

                // Voice Countdown
                if (_audioEnabled)
                  _SettingTile(
                    icon: Icons.record_voice_over,
                    iconColor: AppColors.primaryStart,
                    title: tr.voiceCountdown,
                    subtitle: '"3... 2... 1... FIGHT!"',
                    trailing: Switch(
                      value: _voiceCountdown,
                      onChanged: (value) {
                        setState(() => _voiceCountdown = value);
                        _audioService.setVoiceCountdown(value);
                      },
                      activeTrackColor: AppColors.accent,
                      thumbColor: const WidgetStatePropertyAll(Colors.white),
                    ),
                  ),

                // Vibration
                _SettingTile(
                  icon: Icons.vibration,
                  iconColor: AppColors.accent,
                  title: tr.vibration,
                  subtitle: _vibrationNames[_vibrationIntensity],
                  trailing: _SegmentedSelector(
                    options: _vibrationNames,
                    selectedIndex: _vibrationIntensity,
                    color: AppColors.accent,
                    onChanged: (index) {
                      setState(() => _vibrationIntensity = index);
                      _audioService.setVibrationIntensity(
                          VibrationIntensity.values[index]);
                      _testVibration();
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // Appearance Section
                _SectionHeader(
                  icon: Icons.palette,
                  title: tr.appearance,
                  color: Colors.purple,
                ),
                const SizedBox(height: 16),

                // Theme Color
                _SettingTile(
                  icon: Icons.color_lens,
                  iconColor: _settingsProvider.currentTheme.primaryStart,
                  title: tr.themeColors,
                  subtitle:
                      '${_settingsProvider.currentTheme.emoji} ${_settingsProvider.currentTheme.name}',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(_settingsProvider.allThemes.length,
                        (index) {
                      final theme = _settingsProvider.allThemes[index];
                      final isSelected = _selectedTheme == index;
                      final isPremium = theme.isPremium;
                      final userIsPremium =
                          Provider.of<AuthProvider>(context, listen: false)
                              .isPremium;
                      final isLocked = isPremium && !userIsPremium;

                      return GestureDetector(
                        onTap: () {
                          if (isLocked) {
                            // Show premium dialog
                            _showPremiumThemeDialog(context, theme);
                          } else {
                            _settingsProvider.setTheme(index);
                            setState(() {});
                          }
                        },
                        child: Container(
                          width: 32,
                          height: 32,
                          margin: const EdgeInsets.only(left: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [theme.primaryStart, theme.primaryEnd],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: Colors.white, width: 2)
                                : null,
                          ),
                          child: isLocked
                              ? const Icon(Icons.lock,
                                  color: Colors.white, size: 14)
                              : isSelected
                                  ? const Icon(Icons.check,
                                      color: Colors.white, size: 16)
                                  : null,
                        ),
                      );
                    }),
                  ),
                ),

                // Keep Screen On
                _SettingTile(
                  icon: Icons.brightness_high,
                  iconColor: Colors.purple,
                  title: tr.keepScreenOn,
                  subtitle: tr.keepDuringTimer,
                  trailing: Switch(
                    value: _keepScreenOn,
                    onChanged: (value) {
                      _settingsProvider.setKeepScreenOn(value);
                      if (value) {
                        WakelockPlus.enable();
                      } else {
                        WakelockPlus.disable();
                      }
                      setState(() {});
                    },
                    activeTrackColor: AppColors.accent,
                    thumbColor: const WidgetStatePropertyAll(Colors.white),
                  ),
                ),

                // Font Size
                _SettingTile(
                  icon: Icons.text_fields,
                  iconColor: Colors.purple,
                  title: tr.fontSize,
                  subtitle: _fontSizeNames[_fontSize],
                  trailing: _SegmentedSelector(
                    options: _fontSizeNames,
                    selectedIndex: _fontSize,
                    color: Colors.purple,
                    onChanged: (index) {
                      _settingsProvider
                          .setFontSize(FontSizeOption.values[index]);
                      setState(() {});
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // Language Section
                _SectionHeader(
                  icon: Icons.language,
                  title: tr.language,
                  color: Colors.teal,
                ),
                const SizedBox(height: 16),

                // Language Selector
                _SettingTile(
                  icon: Icons.translate,
                  iconColor: Colors.teal,
                  title: tr.appLanguage,
                  subtitle: _settingsProvider.languageName,
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.teal.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: Colors.teal.withValues(alpha: 0.5)),
                    ),
                    child: DropdownButton<AppLanguage>(
                      value: _settingsProvider.language,
                      dropdownColor: AppColors.backgroundCard,
                      underline: const SizedBox(),
                      icon:
                          const Icon(Icons.arrow_drop_down, color: Colors.teal),
                      isDense: true,
                      items: _languages.map((lang) {
                        return DropdownMenuItem<AppLanguage>(
                          value: lang['code'] as AppLanguage,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(lang['flag'] as String,
                                  style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Text(
                                lang['name'] as String,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (AppLanguage? newLang) {
                        if (newLang != null) {
                          _settingsProvider.setLanguage(newLang);
                          setState(() {});
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // About Section
                _SectionHeader(
                  icon: Icons.info_outline,
                  title: tr.info,
                  color: AppColors.secondary,
                ),
                const SizedBox(height: 16),

                _SettingTile(
                  icon: Icons.sports_martial_arts,
                  iconColor: AppColors.secondary,
                  title: tr.appName,
                  subtitle: '${tr.appVersion} 1.0.0',
                ),

                _SettingTile(
                  icon: Icons.code,
                  iconColor: AppColors.secondary,
                  title: tr.madeWithFlutter,
                  subtitle: tr.forFighters,
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SettingTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: iconColor.withValues(alpha: 0.8),
                      ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _SegmentedSelector extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final Color color;
  final ValueChanged<int> onChanged;

  const _SegmentedSelector({
    required this.options,
    required this.selectedIndex,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(options.length, (index) {
          final isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onChanged(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? color.withValues(alpha: 0.3) : null,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                options[index].substring(
                    0, options[index].length > 3 ? 3 : options[index].length),
                style: TextStyle(
                  color: isSelected ? color : AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
