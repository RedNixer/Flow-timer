import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'tabs/home_tab.dart';
import 'workout_screen.dart';
import 'stats_screen.dart';
import 'profile_screen.dart';
import '../providers/settings_provider.dart';
import '../utils/theme.dart';
import '../utils/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeTab(),
    const WorkoutScreen(),
    const StatsScreen(),
    const ProfileScreen(),
  ];

  // Translated titles - use getter for dynamic updates
  List<String> get _titles => [
    tr.pointFight,
    tr.workoutsNav,
    tr.stats,
    tr.profile,
  ];
  
  final List<IconData> _icons = [
    Icons.home_rounded,
    Icons.fitness_center_rounded,
    Icons.bar_chart_rounded,
    Icons.person_rounded,
  ];
  
  final List<IconData> _iconsOutlined = [
    Icons.home_outlined,
    Icons.fitness_center_outlined,
    Icons.bar_chart_outlined,
    Icons.person_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    // Watch settings for language changes
    Provider.of<SettingsProvider>(context);
    
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(4, (index) {
                final isSelected = _currentIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSelected ? 20 : 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [
                                AppColors.primaryStart.withOpacity(0.2),
                                AppColors.primaryEnd.withOpacity(0.1),
                              ],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(16),
                      border: isSelected
                          ? Border.all(
                              color: AppColors.primaryStart.withOpacity(0.3),
                            )
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? _icons[index] : _iconsOutlined[index],
                          color: isSelected
                              ? AppColors.primaryStart
                              : AppColors.textSecondary,
                          size: 24,
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 8),
                          Text(
                            _titles[index].split(' ').first,
                            style: TextStyle(
                              color: AppColors.primaryStart,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
