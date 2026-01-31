import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:developer' as developer;
import 'supabase_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  developer.log("Handling a background message: ${message.messageId}");
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // 1. Request permissions
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      developer.log('User granted notification permission');
    }

    // 2. Initialize local notifications
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(initSettings);

    // 3. Handle messages when app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      developer.log('Got a message in foreground: ${message.data}');
      _showLocalNotification(message);
    });

    // 4. Update Token in database if user is logged in
    _updateTokenInDatabase();
  }

  static Future<void> _updateTokenInDatabase() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      String? token = await _messaging.getToken();
      if (token != null) {
        await SupabaseService.client
            .from('profiles')
            .update({'fcm_token': token})
            .eq('id', user.id);
        developer.log('FCM Token updated for user: ${user.id}');
      }
    } catch (e) {
      developer.log('Error updating FCM token: $e');
    }
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'booking_channel',
          'Booking Notifications',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
        );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'تنبيه جديد',
      message.notification?.body ?? '',
      details,
    );
  }

  static Future<void> sendNotification({
    required String targetUserId,
    required String title,
    required String body,
  }) async {
    try {
      final response = await SupabaseService.client
          .from('profiles')
          .select('fcm_token')
          .eq('id', targetUserId)
          .maybeSingle();

      final token = response?['fcm_token'];
      if (token == null) {
        developer.log('No FCM token found for user: $targetUserId');
        return;
      }

      developer.log('Logic to send FCM to $token: $title - $body');
    } catch (e) {
      developer.log('Error in sendNotification: $e');
    }
  }
}
