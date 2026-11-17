
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;
  static bool _tokenListenerInitialized = false;
  static bool _messageListenerInitialized = false;

  // ================================
  // AMBIL DAN SIMPAN FCM TOKEN
  // ================================

  static Future<void> getFCMToken({String? uid}) async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    final token = await FirebaseMessaging.instance.getToken();

    debugPrint('FCM TOKEN: $token');

    final userId = uid ?? FirebaseAuth.instance.currentUser?.uid;

    if (token != null && userId != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .set({
        'fcmToken': token,
      }, SetOptions(merge: true));

      debugPrint('FCM Token berhasil disimpan untuk $userId');
    } else {
      debugPrint('FCM Token belum disimpan');
    }
  }

  // ================================
  // SIMPAN TOKEN
  // ================================

  static Future<void> saveFCMToken(String token) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({
      'fcmToken': token,
    }, SetOptions(merge: true));

    debugPrint('FCM Token berhasil disimpan');
  }

  // ================================
  // TOKEN REFRESH LISTENER
  // ================================

  static void listenTokenRefresh() {
    if (_tokenListenerInitialized) return;

    _tokenListenerInitialized = true;

    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      debugPrint('FCM TOKEN UPDATED: $token');

      await saveFCMToken(token);
    });
  }

  // ================================
  // FOREGROUND MESSAGE LISTENER
  // ================================

  static void listenForegroundMessage() {
    if (_messageListenerInitialized) return;

    _messageListenerInitialized = true;

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint('FCM FOREGROUND DITERIMA');
      debugPrint('Title: ${message.notification?.title}');
      debugPrint('Body: ${message.notification?.body}');
      debugPrint('Data: ${message.data}');

      final notification = message.notification;

      if (notification != null) {
        await showNotification(
          id: message.messageId?.hashCode ??
              DateTime.now().millisecondsSinceEpoch.remainder(100000),
          title: notification.title ?? 'Notifikasi',
          body: notification.body ?? '',
        );
      }
    });
  }

  // ================================
  // BACKGROUND MESSAGE HANDLER
  // ================================

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    debugPrint('FCM BACKGROUND DITERIMA');
    debugPrint('Title: ${message.notification?.title}');
    debugPrint('Data: ${message.data}');
  }

  // ================================
  // INITIALIZE NOTIFICATION
  // ================================

  static Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo));

    // Android initialization
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(settings);

    // Request Android notification permission
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // Request Firebase permission
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Android notification channel
    const channel = AndroidNotificationChannel(
      'general_channel',
      'General Notifications',
      description: 'Notifikasi aplikasi',
      importance: Importance.max,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Ambil token
    await getFCMToken();

    // Listen token refresh
    listenTokenRefresh();

    // Listen foreground message
    listenForegroundMessage();

    _initialized = true;

    debugPrint('NotificationService berhasil diinisialisasi');
  }

  // ================================
  // SHOW LOCAL NOTIFICATION
  // ================================

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'general_channel',
        'General Notifications',
        channelDescription: 'Notifikasi aplikasi',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      ),
    );

    await _notifications.show(
      id,
      title,
      body,
      details,
    );
  }

  // ================================
  // SEND INVITATION NOTIFICATION
  // ================================

  static Future<void> sendInvitationNotification(
    String invitationId,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login');
    }

    final idToken = await user.getIdToken();

    if (idToken == null) {
      throw Exception('Firebase ID Token tidak tersedia');
    }

    const renderUrl =
        'https://flutter-notifier.onrender.com/send-invitation-notification';

    final response = await http.post(
      Uri.parse(renderUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $idToken',
      },
      body: jsonEncode({
        'invitationId': invitationId,
      }),
    );

    debugPrint('RENDER STATUS: ${response.statusCode}');
    debugPrint('RENDER RESPONSE: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal mengirim notifikasi: ${response.body}',
      );
    }
  }

  // ================================
  // SCHEDULE DAILY
  // ================================

  static Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(
        const Duration(days: 1),
      );
    }

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'scheduled_channel',
          'Scheduled Notifications',
          channelDescription: 'Pengingat terjadwal',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode:
          AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ================================
  // SCHEDULE WEEKLY
  // ================================

  static Future<void> scheduleWeekly({
    required int id,
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    while (scheduledDate.weekday != weekday ||
        !scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(
        const Duration(days: 1),
      );
    }

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'scheduled_channel',
          'Scheduled Notifications',
          channelDescription: 'Pengingat terjadwal',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode:
          AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents:
          DateTimeComponents.dayOfWeekAndTime,
    );
  }

  // ================================
  // CANCEL NOTIFICATION
  // ================================

  static Future<void> cancel(int id) async {
    await _notifications.cancel(id);
  }

  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}
