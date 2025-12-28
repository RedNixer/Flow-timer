import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io' show Platform;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  
  // Callback for when notification is tapped
  static Function()? onNotificationTap;

  Future<void> init() async {
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // iOS settings
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notification tapped!');
          if (onNotificationTap != null) {
            onNotificationTap!();
          }
        },
      );
      
      // Request notification permission on Android 13+
      if (Platform.isAndroid) {
        await _requestPermission();
      }
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  Future<void> _requestPermission() async {
    try {
      final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        await androidPlugin.requestNotificationsPermission();
      }
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
    }
  }

  // Show persistent notification while timer is running
  Future<void> showTimerNotification({
    required String title,
    required String body,
    required bool isRunning,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'timer_channel',
      'Timer',
      channelDescription: 'Timer notification',
      importance: Importance.high,
      priority: Priority.high,
      ongoing: true,
      autoCancel: false,
      showWhen: false,
      playSound: false,
      enableVibration: false,
      icon: '@mipmap/ic_launcher',
    );
    
    const details = NotificationDetails(android: androidDetails);
    
    await _notifications.show(
      1,
      title,
      body,
      details,
    );
  }

  // Update timer notification
  Future<void> updateTimerNotification({
    required String phase,
    required String timeLeft,
    required int currentRound,
    required int totalRounds,
  }) async {
    await showTimerNotification(
      title: '⏱️ $phase - $timeLeft',
      body: 'Round $currentRound/$totalRounds • Tocca per tornare',
      isRunning: true,
    );
  }

  // Cancel timer notification
  Future<void> cancelTimerNotification() async {
    await _notifications.cancel(1);
  }

  // Cancel all notifications
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}
