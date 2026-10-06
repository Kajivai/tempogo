import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:tempogo/core/network/ride_event_bus.dart';
import 'package:tempogo/core/routes/routes.dart';
import 'package:tempogo/core/utils/injection_container.dart';
import 'package:tempogo/core/utils/local_storage.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_bloc.dart';
import 'package:tempogo/features/notification_screen/bloc/notification_event.dart';

class NetworkService {
  static final InternetConnection connection = InternetConnection();
  static String? fcmToken;
  static Future<bool> checkConnection() {
    return connection.hasInternetAccess;
  }

  // This widget is the root of your application.
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  final GlobalKey<NavigatorState> firebaseNavigatorKey =
      GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> scaffoldKey =
      GlobalKey<ScaffoldMessengerState>();
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'Used for important notifications',
      importance: Importance.max,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  Future<void> showNotification(String title, String body) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'high_importance_channel',
          'High Importance Notifications',
          channelDescription: 'Important notifications',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }

  /// Routes a push to the right place based on data['type'].
  ///
  /// Returns [true] if the notification was addressed to the currently
  /// logged-in user and should show a banner, [false] if it should be
  /// silently ignored (wrong target_user_id).
  ///
  /// IMPORTANT: this is properly awaited before showNotification() is called.
  Future<bool> _routePush(
    Map<String, dynamic> data, {
    bool fromForeground = false,
  }) async {
    // Guard: ignore notifications addressed to a different user.
    // FCM data values are always strings, so compare as strings.
    final targetUserId = data['target_user_id'];
    if (targetUserId != null) {
      final myUserId = await LocalStorage.getInt(LocalStorage.id);
      if (myUserId == 0) {
        // Not logged in yet — drop all targeted notifications.
        print('🔕 Not logged in, dropping notification for $targetUserId');
        return false;
      }
      if (targetUserId.toString() != myUserId.toString()) {
        print('🔕 Ignoring notification for user $targetUserId (I am $myUserId)');
        return false;
      }
    }

    switch (data['type']) {
      // RIDER: a new offer.
      case 'RIDE_REQUEST':
        if (fromForeground) {
          getIt<NotificationBloc>().add(NewRideRequestEvent(data));
        }
        break;

      // RIDER: the passenger cancelled — drop the card locally.
      case 'RIDE_CANCELLED':
        final id = data['request_id']?.toString();
        if (id != null) {
          getIt<NotificationBloc>().add(RideRequestRemovedEvent(id));
        }
        break;

      // PASSENGER (accepted / declined / timed out) and both sides
      // (completed): HomeBloc handles these via the event bus.
      case 'RIDE_ACCEPTED':
      case 'RIDE_REJECTED_BY_RIDER':
      case 'RIDE_CANDIDATE_TIMED_OUT':
      case 'RIDE_COMPLETED':
        getIt<RideEventBus>().emit(Map<String, dynamic>.from(data));
        break;
    }

    return true; // notification is for this user — show the banner
  }

  /// Notification tapped while the app was in the background / terminated.
  void _onOpened(RemoteMessage message) async {
    final shouldAct = await _routePush(message.data, fromForeground: false);
    if (!shouldAct) return;

    if (message.data['type'] == 'RIDE_REQUEST') {
      firebaseNavigatorKey.currentState?.pushNamed(
        Routes.notificationPageRoute,
      );
    }
  }

  void configureFirebaseMessaging() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print(
        '🔔 onMessage FIRED: title=${message.notification?.title} data=${message.data}',
      );

      // ✅ AWAIT _routePush so the target_user_id guard actually runs
      // before we decide whether to show the banner.
      final shouldShow = await _routePush(message.data, fromForeground: true);

      // Only show a banner when (a) the push is for this user AND
      // (b) it actually carries notification content.
      // Data-only pushes (e.g. RIDE_CANCELLED) are always silent.
      if (shouldShow) {
        final notification = message.notification;
        if (notification != null) {
          showNotification(
            notification.title ?? 'New Notification',
            notification.body ?? '',
          );
        }
      }
    });

    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundMessageHandler);
    FirebaseMessaging.onMessageOpenedApp.listen(_onOpened);

    // App was terminated and launched by tapping a notification.
    messaging.getInitialMessage().then((message) {
      if (message != null) _onOpened(message);
    });
  }

  Future<void> initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        firebaseNavigatorKey.currentState?.pushNamed(
          Routes.notificationPageRoute,
        );
      },
    );
  }

  Future<void> notificationsPermission() async {
    final settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    print('FCM Permission: ${settings.authorizationStatus}');

    final androidImplementation = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidImplementation?.requestNotificationsPermission();

    final token = await messaging.getToken();
    print("FCM Token: $token");
    fcmToken = token;
  }
}

// ✅ MUST be a top-level function, not inside a class
@pragma('vm:entry-point')
Future<void> firebaseBackgroundMessageHandler(RemoteMessage message) async {
  final targetUserId = message.data['target_user_id'];
  if (targetUserId != null) {
    final myUserId = await LocalStorage.getInt(LocalStorage.id);
    // Both are compared as strings — FCM data values are always strings
    if (myUserId == 0 || targetUserId.toString() != myUserId.toString()) {
      print('🔕 Background: ignoring notification for $targetUserId (I am $myUserId)');
      return;
    }
  }
  print('🔔 onBackgroundMessage: ${message.data}');
}