import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../screens/recipe_details_screen.dart';
import 'api_service.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  static const int reminderHour = 10;
  static const int reminderMinute = 0;

  static const String _payload = 'random_recipe';
  static const String _topic = 'daily_recipe';

  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();
  final ApiService _api = ApiService();

  bool _openRecipeOnLaunch = false;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_recipe_channel',
      'Recipe of the day',
      channelDescription: 'Daily reminder to check the random recipe',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> init() async {
    try {
      await _initLocalNotifications();
      await _initFirebaseMessaging();
      await scheduleDailyReminder();
    } catch (e) {
      debugPrint('Notification setup failed: $e');
    }
  }

  Future<void> _initLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == _payload) {
          openRandomRecipe();
        }
      },
    );

    final launchDetails =
    await _localNotifications.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _openRecipeOnLaunch = true;
    }

    await _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _localNotifications
        .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Skopje'));
  }

  Future<void> scheduleDailyReminder() async {
    await _localNotifications.zonedSchedule(
      0,
      'Recipe of the day',
      'Open the app and see today\'s random recipe!',
      _nextReminderTime(),
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: _payload,
    );
  }

  tz.TZDateTime _nextReminderTime() {
    final now = tz.TZDateTime.now(tz.local);
    var time = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      reminderHour,
      reminderMinute,
    );

    if (time.isBefore(now)) {
      time = time.add(const Duration(days: 1));
    }
    return time;
  }

  Future<void> showTestNotification() async {
    await _localNotifications.show(
      1,
      'Recipe of the day',
      'Tap to see a random recipe!',
      _details,
      payload: _payload,
    );
  }

  Future<void> _initFirebaseMessaging() async {
    final messaging = FirebaseMessaging.instance;

    await messaging.requestPermission(alert: true, badge: true, sound: true);

    try {
      await messaging.subscribeToTopic(_topic);
      final token = await messaging.getToken();
      debugPrint('FCM token: $token');
    } catch (e) {
      debugPrint('Could not subscribe to the topic: $e');
    }

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification != null) {
        _localNotifications.show(
          notification.hashCode,
          notification.title,
          notification.body,
          _details,
          payload: _payload,
        );
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      openRandomRecipe();
    });

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _openRecipeOnLaunch = true;
    }
  }

  Future<void> handleLaunchFromNotification() async {
    if (_openRecipeOnLaunch) {
      _openRecipeOnLaunch = false;
      await openRandomRecipe();
    }
  }

  Future<void> openRandomRecipe() async {
    try {
      final meal = await _api.getRandomMeal();
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => RecipeDetailsScreen(meal: meal),
        ),
      );
    } catch (e) {
      debugPrint('Could not open the random recipe: $e');
    }
  }
}