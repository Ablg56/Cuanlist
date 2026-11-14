import 'package:firebase_auth/firebase_auth.dart';

import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Impor file router Anda tempat rootNavigatorKey didefinisikan
import 'app_router.dart';

import 'package:flutter/widgets.dart';

import 'app_router.dart';

Future<void> navigateFromData(Map<String, dynamic> data) async {
  // tunggu auth siap supaya redirect router tidak membuang navigasi
  await FirebaseAuth.instance.authStateChanges().first;

  WidgetsBinding.instance.addPostFrameCallback((_) {
    final type = data['type'];
    if (type == 'invitation') {
      appRouter.push(
        '/invitation-detail',
        extra: {
          'walletId': data['walletId'],
          'invitationId': data['invitationId'],
        },
      );
    } else if (type == 'history') {
      appRouter.go('/history-transaksi');
    }
  });
}
// void navigateFromData(Map<String, dynamic> data) {
//   WidgetsBinding.instance.addPostFrameCallback((_) {
//     final type = data['type'];
//     if (type == 'invitation') {
//       appRouter.push(
//         '/invitation-detail',
//         extra: {
//           'walletId': data['walletId'],
//           'invitationId': data['invitationId'],
//         },
//       );
//     } else if (type == 'history') {
//       appRouter.go('/history-transaksi');
//     }
//   });
// }

// class FCMService {
//   final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

//   Future<void> initialize() async {
//     final initial = await _firebaseMessaging.getInitialMessage();
//     if (initial != null) {
//       await FirebaseAuth.instance.authStateChanges().first; // tunggu auth siap
//       navigateFromData(initial.data);
//     }
//     FirebaseMessaging.onMessageOpenedApp.listen(
//       (m) => navigateFromData(m.data),
//     );
//   }

//   // Fungsi navigasi eksplisit menggunakan GoRouter & rootNavigatorKey
//   void _handleNavigation(RemoteMessage message) {
//     log("Handling navigation: ${message.data}");

//     final routeType = message.data['type'];

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (routeType == 'invitation') {
//         appRouter.push(
//           '/invitation-detail',
//           extra: {
//             'walletId': message.data['walletId'],
//             'invitationId': message.data['invitationId'],
//           },
//         );
//       } else if (routeType == 'history') {
//         appRouter.go('/history-transaksi');
//       }
//     });
//   }
// }
