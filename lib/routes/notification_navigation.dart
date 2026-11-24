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
    } else if (type == 'reminder') {
      final id = (data['archiveId'] ?? data['reminderId'])?.toString();
      if (id != null && id.isNotEmpty) {
        appRouter.push('/reminder-detail', extra: id);
      }
    } else if (type == 'history') {
      appRouter.go('/history-transaksi');
    }
  });
}
