import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
// Firebase and AdMob removed - causing iOS build issues
import 'providers/timer_provider.dart';
import 'providers/workout_provider.dart';
import 'providers/stats_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/auth_choice_screen.dart';
import 'screens/reaction_game_screen.dart';
import 'screens/timer_screen.dart';
import 'screens/auth/login_screen.dart';
import 'models/workout.dart';
import 'utils/theme.dart';
import 'services/notification_service.dart';
import 'services/audio_service.dart';
import 'services/secure_storage_service.dart';
// import 'services/ad_service.dart';  // Disabled
import 'providers/settings_provider.dart';

// Global navigator key for notification navigation
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Firebase disabled - causes iOS build issues
  // if (Platform.isAndroid) {
  //   try {
  //     await Firebase.initializeApp();
  //   } catch (e) {
  //     debugPrint('Firebase init failed: $e');
  //   }
  // }
  
  try {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  } catch (e) {
    debugPrint('Orientation setting failed: $e');
  }
  
  // Initialize services with try-catch for iOS compatibility
  try {
    await NotificationService().init();
  } catch (e) {
    debugPrint('NotificationService init failed: $e');
  }
  
  try {
    await AudioService().init();
  } catch (e) {
    debugPrint('AudioService init failed: $e');
  }
  
  try {
    await SettingsProvider().init();
  } catch (e) {
    debugPrint('SettingsProvider init failed: $e');
  }
  
  // AdMob disabled - causes iOS build issues
  // if (Platform.isAndroid) {
  //   try {
  //     await AdService().init();
  //   } catch (e) {
  //     debugPrint('AdService init failed: $e');
  //   }
  // }
  
  // Initialize providers
  final authProvider = AuthProvider();
  final statsProvider = StatsProvider();
  
  // Connect auth token to stats provider for cloud sync
  authProvider.addTokenListener((token) {
    statsProvider.setAuthToken(token);
  });
  
  // Load auth token (will trigger stats sync if token exists)
  try {
    await authProvider.loadToken();
  } catch (e) {
    debugPrint('AuthProvider loadToken failed: $e');
  }
  
  // Set notification tap callback
  NotificationService.onNotificationTap = () {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const TimerScreen()),
      (route) => route.isFirst,
    );
  };
  
  // Check if first launch (onboarding needed)
  bool isFirstLaunch = false;
  try {
    // TEMPORARY: Reset onboarding to test welcome screen (REMOVE THIS LINE AFTER TESTING)
    await SecureStorageService.resetOnboarding();
    
    isFirstLaunch = !(await SecureStorageService.isOnboardingCompleted());
  } catch (e) {
    debugPrint('Error checking onboarding: $e');
  }
  
  runApp(PointFightTrainerApp(
    authProvider: authProvider,
    statsProvider: statsProvider,
    isFirstLaunch: isFirstLaunch,
  ));
}

class PointFightTrainerApp extends StatelessWidget {
  final AuthProvider authProvider;
  final StatsProvider statsProvider;
  final bool isFirstLaunch;
  
  const PointFightTrainerApp({
    super.key,
    required this.authProvider,
    required this.statsProvider,
    this.isFirstLaunch = false,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: statsProvider),
        ChangeNotifierProvider(create: (_) => TimerProvider()),
        ChangeNotifierProvider(create: (_) => WorkoutProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Point Fight Trainer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: isFirstLaunch
            ? const WelcomeScreen()
            : Consumer<AuthProvider>(
                builder: (context, authProv, _) {
                  if (authProv.isLoading) {
                    return const SplashScreen();
                  }
                  // If logged in, go to splash then home
                  // If not logged in, show auth choice screen
                  return authProv.isLoggedIn ? const SplashScreen() : const AuthChoiceScreen();
                },
              ),
        onGenerateRoute: (settings) {
          if (settings.name == '/reaction') {
            final workout = settings.arguments as Workout;
            return MaterialPageRoute(
              builder: (_) => ReactionGameScreen(workout: workout),
            );
          }
          if (settings.name == '/timer') {
            return MaterialPageRoute(
              builder: (_) => const TimerScreen(),
            );
          }
          return null;
        },
      ),
    );
  }
}
