import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../screens/procurement_tracking_screen.dart';
import '../screens/payment_status_screen.dart';
import '../screens/notifications_screen.dart';
import '../state/app_state.dart';

/// Top-level background message handler required by Firebase Messaging.
/// Must be an entry point so Flutter doesn't tree-shake it in release mode.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {
    // If Firebase configuration is not present, ignore background init failure
  }
  debugPrint('[FarmFlow FCM] Background message received: ${message.messageId}');
  debugPrint('[FarmFlow FCM] Title: ${message.notification?.title ?? message.data['title']}');
  debugPrint('[FarmFlow FCM] Body: ${message.notification?.body ?? message.data['body']}');
}

/// Core Android Notification Service for FarmFlow.
/// Manages FCM push notifications, Android system notifications, notification channels,
/// and deep-linking navigation without fake popups or mock SnackBars.
class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  /// Global navigator key to navigate to target screens upon notification tap
  /// without requiring a BuildContext.
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool _isFirebaseInitialized = false;
  String? _fcmToken;

  /// Android Notification Channel constants
  static const String channelId = 'farmflow_updates';
  static const String channelName = 'FarmFlow Updates';
  static const String channelDescription =
      'Real-time notifications for procurement slots, produce inspection, and payments.';

  static const AndroidNotificationChannel _androidChannel = AndroidNotificationChannel(
    channelId,
    channelName,
    description: channelDescription,
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  /// Returns true if Firebase Core was successfully initialized
  bool get isFirebaseInitialized => _isFirebaseInitialized;

  /// Returns the current device's real FCM token (null if Firebase not yet initialized)
  String? get fcmToken => _fcmToken;

  /// Initializes local notifications, notification channels, permissions, and FCM.
  Future<void> initialize() async {
    if (_isInitialized) return;

    // 1. Initialize timezone database for scheduled slot reminders
    tz.initializeTimeZones();

    // 2. Initialize Flutter Local Notifications for Android system notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // 3. Create high-importance Android Notification Channel
    final androidImplementation = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(_androidChannel);

      // 4. Request Android 13+ POST_NOTIFICATIONS permission
      await androidImplementation.requestNotificationsPermission();
    }

    // 5. Initialize Firebase and Firebase Cloud Messaging safely
    await _initFirebaseMessaging();

    _isInitialized = true;
    debugPrint('[FarmFlow Notifications] NotificationService successfully initialized.');
  }

  /// Initializes Firebase and sets up FCM listeners.
  Future<void> _initFirebaseMessaging() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _isFirebaseInitialized = true;
      debugPrint('[FarmFlow FCM] Firebase core initialized successfully.');

      final messaging = FirebaseMessaging.instance;

      // Request notification permissions for FCM
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      debugPrint('[FarmFlow FCM] Permission status: ${settings.authorizationStatus}');

      // Register top-level background handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // Retrieve real FCM device token
      try {
        _fcmToken = await messaging.getToken();
        if (_fcmToken != null) {
          debugPrint('====================================================');
          debugPrint('[FarmFlow FCM Device Token]:');
          debugPrint(_fcmToken);
          debugPrint('====================================================');
        }
      } catch (tokenError) {
        debugPrint('[FarmFlow FCM] Unable to get FCM token: $tokenError');
      }

      // Listen for token refreshes
      messaging.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        debugPrint('[FarmFlow FCM] Token refreshed: $newToken');
      });

      // Foreground message listener: show real system notification
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('[FarmFlow FCM] Foreground message received: ${message.messageId}');
        _showNotificationFromRemoteMessage(message);
      });

      // Notification tap when app was in background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('[FarmFlow FCM] App opened from background via notification: ${message.data}');
        _handleNotificationNavigation(message.data);
      });

      // Notification tap when app was launched from completely terminated state
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('[FarmFlow FCM] App launched from terminated state via notification: ${initialMessage.data}');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleNotificationNavigation(initialMessage.data);
        });
      }
    } catch (e) {
      _isFirebaseInitialized = false;
      debugPrint('[FarmFlow FCM] Firebase setup note: $e');
      debugPrint('[FarmFlow FCM] Note: If google-services.json is not yet added, local system notifications and event dispatching continue to function normally.');
    }
  }

  /// Displays an incoming FCM RemoteMessage as a real Android system notification.
  Future<void> _showNotificationFromRemoteMessage(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title'] ?? 'FarmFlow Update';
    final body = message.notification?.body ?? message.data['body'] ?? '';
    final payload = jsonEncode(message.data);

    await showSystemNotification(
      id: message.messageId.hashCode,
      title: title,
      body: body,
      payload: payload,
    );
  }

  /// Displays a REAL Android system notification in the notification shade and heads-up banner.
  Future<void> showSystemNotification({
    int? id,
    required String title,
    required String body,
    String? payload,
  }) async {
    final notificationId = id ?? DateTime.now().millisecondsSinceEpoch.remainder(100000);

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF1B5E20), // FarmFlow primary green
      enableLights: true,
      enableVibration: true,
      styleInformation: BigTextStyleInformation(''),
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      notificationId,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  /// Schedules a time-based Android system notification (e.g. 30 minutes before procurement slot).
  Future<void> scheduleSlotReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    // If scheduled time is already in the past, do not schedule
    if (scheduledDate.isBefore(DateTime.now())) {
      debugPrint('[FarmFlow Notifications] Reminder time is in the past; skipping schedule.');
      return;
    }

    final tzDateTime = tz.TZDateTime.from(scheduledDate, tz.local);

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF1B5E20),
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.zonedSchedule(
      id,
      title,
      body,
      tzDateTime,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );

    debugPrint('[FarmFlow Notifications] Scheduled reminder for: $scheduledDate (ID: $id)');
  }

  /// Handles notification tap response from flutter_local_notifications.
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('[FarmFlow Notifications] Notification tapped. Payload: ${response.payload}');
    if (response.payload == null || response.payload!.isEmpty) return;

    try {
      final Map<String, dynamic> data = jsonDecode(response.payload!);
      _handleNotificationNavigation(data);
    } catch (e) {
      debugPrint('[FarmFlow Notifications] Error parsing tap payload: $e');
    }
  }

  /// Deep-links to the appropriate FarmFlow screen based on payload data.
  void _handleNotificationNavigation(Map<String, dynamic> data) {
    final route = data['route']?.toString() ?? data['action']?.toString();
    debugPrint('[FarmFlow Notifications] Navigating to route: $route with data: $data');

    final navState = navigatorKey.currentState;
    if (navState == null) {
      debugPrint('[FarmFlow Notifications] Navigator state not available yet.');
      return;
    }

    final context = navigatorKey.currentContext;
    FarmFlowState? appState;
    if (context != null) {
      try {
        appState = FarmFlowProvider.of(context);
      } catch (_) {}
    }

    switch (route) {
      case 'slot_confirmed':
      case 'booking_details':
        final activeBooking = appState?.currentActiveBooking;
        if (activeBooking != null) {
          navState.push(
            MaterialPageRoute(
              builder: (_) => ProcurementTrackingScreen(booking: activeBooking),
            ),
          );
        } else {
          navState.push(
            MaterialPageRoute(
              builder: (_) => const NotificationsScreen(),
            ),
          );
        }
        break;

      case 'procurement_tracking':
      case 'quality_verified':
      case 'produce_accepted':
      case 'farmer_arrived':
        final activeBooking = appState?.currentActiveBooking;
        if (activeBooking != null) {
          navState.push(
            MaterialPageRoute(
              builder: (_) => ProcurementTrackingScreen(booking: activeBooking),
            ),
          );
        } else {
          navState.push(
            MaterialPageRoute(
              builder: (_) => const NotificationsScreen(),
            ),
          );
        }
        break;

      case 'payment_summary':
      case 'payment_received':
      case 'payment_completed':
        navState.push(
          MaterialPageRoute(
            builder: (_) => const PaymentStatusScreen(),
          ),
        );
        break;

      case 'notifications':
      default:
        navState.push(
          MaterialPageRoute(
            builder: (_) => const NotificationsScreen(),
          ),
        );
        break;
    }
  }
}
