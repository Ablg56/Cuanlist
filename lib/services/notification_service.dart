import 'package:flutter/services.dart';

import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../firebase_options.dart';
import '../routes/notification_navigation.dart';

class NotificationService {
  static bool _initialized = false;
  static bool _tokenListenerInitialized = false;
  static bool _messageListenerInitialized = false;

  // =====================================================
  // INITIALIZE
  // =====================================================

  static Future<void> initialize() async {
    if (_initialized) return;

    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    await getFCMToken();

    listenTokenRefresh();
    listenForegroundMessage();

    // Notifikasi ketika aplikasi dibuka dari background.
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('NOTIFICATION OPENED FROM BACKGROUND');
      navigateFromData(message.data);
    });

    // Notifikasi ketika aplikasi dibuka dari terminated.
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      navigateFromData(initialMessage.data);
    }
    _nativeChannel.setMethodCallHandler((call) async {
      if (call.method == 'onNotificationTap') {
        navigateFromData(Map<String, dynamic>.from(call.arguments as Map));
      }
    });

    // kalau app mati lalu dibuka dari notif native
    final tap = await _nativeChannel.invokeMethod<Map>(
      'getInitialNotification',
    );
    if (tap != null) navigateFromData(Map<String, dynamic>.from(tap));
    
    _initialized = true;

    debugPrint('FULL FCM INITIALIZED');
  }

  // =====================================================
  // TOKEN
  // =====================================================

  static Future<void> getFCMToken({String? uid}) async {
    final token = await FirebaseMessaging.instance.getToken();

    debugPrint('FCM TOKEN: $token');

    final userId = uid ?? FirebaseAuth.instance.currentUser?.uid;

    if (token != null && userId != null) {
      await FirebaseFirestore.instance.collection('users').doc(userId).set({
        'fcmToken': token,
      }, SetOptions(merge: true));
    }
  }

  static Future<void> saveFCMToken(String token) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }

  static void listenTokenRefresh() {
    if (_tokenListenerInitialized) return;

    _tokenListenerInitialized = true;

    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      debugPrint('FCM TOKEN UPDATED: $token');
      await saveFCMToken(token);
    });
  }

  // =====================================================
  // FOREGROUND
  // =====================================================

  static void listenForegroundMessage() {
    if (_messageListenerInitialized) return;

    _messageListenerInitialized = true;

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint('FCM FOREGROUND DITERIMA');
      debugPrint('TITLE: ${message.notification?.title}');
      debugPrint('BODY: ${message.notification?.body}');
      debugPrint('DATA: ${message.data}');

      await showNativeNotification(message);
    });
  }

  // =====================================================
  // BACKGROUND
  // =====================================================

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    debugPrint('FCM BACKGROUND DITERIMA');
    debugPrint('DATA: ${message.data}');
  }

  // =====================================================
  // SEND INVITATION THROUGH RENDER
  // =====================================================

  static Future<void> sendInvitationNotification(String invitationId) async {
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
      body: jsonEncode({'invitationId': invitationId}),
    );

    debugPrint('RENDER STATUS: ${response.statusCode}');
    debugPrint('RENDER RESPONSE: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Gagal mengirim notifikasi: ${response.body}');
    }
  }

  static const MethodChannel _nativeChannel = MethodChannel(
    'com.example.cuanlist/notifications',
  );

  static Future<void> showNativeNotification(RemoteMessage message) async {
    final notification = message.notification;

    if (notification == null) return;

    await _nativeChannel.invokeMethod('showNotification', {
      'title': notification.title ?? 'Notifikasi Cuanlist',
      'body': notification.body ?? '',
      'invitationId': message.data['invitationId'] ?? '',
      'walletId': message.data['walletId'] ?? '',
      'type': message.data['type'] ?? '',
    });
  }
}
