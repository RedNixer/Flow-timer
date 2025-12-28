import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'providers/timer_provider.dart';
import 'providers/workout_provider.dart';
import 'providers/stats_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/reaction_game_screen.dart';
import 'screens/timer_screen.dart';
import 'screens/auth/login_screen.dart';
import 'models/workout.dart';
import 'utils/theme.dart';
import 'services/notification_service.dart';
import 'services/audio_service.dart';
import 'services/ad_service.dart';
import 'providers/settings_provider.dart';

// Global navigator key for notification navigation
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Firebase Analytics instance (only used on Android)
FirebaseAnalytics? analytics;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase only on Android (iOS doesn't have GoogleService-Info.plist)
  if (Platform.isAndroid) {
    await Firebase.initializeApp();
    analytics = FirebaseAnalytics.instance;
  }
  
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // Initialize services
  await NotificationService().init();
  await AudioService().init();
  await SettingsProvider().init();
  
  // Initialize AdMob only on Android (iOS doesn't have AdMob config)
  if (Platform.isAndroid) {
    await AdService().init();
  }
  
  // Initialize providers
  final authProvider = AuthProvider();
  final statsProvider = StatsProvider();
  
  // Connect auth token to stats provider for cloud sync
  authProvider.addTokenListener((token) {
    statsProvider.setAuthToken(token);
  });
  
  // Load auth token (will trigger stats sync if token exists)
  await authProvider.loadToken();
  
  // Set notification tap callback
  NotificationService.onNotificationTap = () {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const TimerScreen()),
      (route) => route.isFirst,
    );
  };
  
  runApp(PointFightTrainerApp(
    authProvider: authProvider,
    statsProvider: statsProvider,
  ));
}

class PointFightTrainerApp extends StatelessWidget {
  final AuthProvider authProvider;
  final StatsProvider statsProvider;
  
  const PointFightTrainerApp({
    super.key,
    required this.authProvider,
    required this.statsProvider,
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
        home: Consumer<AuthProvider>(
          builder: (context, authProv, _) {
            if (authProv.isLoading) {
              return const SplashScreen();
            }
            return authProv.isLoggedIn ? const SplashScreen() : const LoginScreen();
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
