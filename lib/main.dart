import 'package:firebase_auth/firebase_auth.dart';

import 'cuanlist_db.dart';
import 'services/notification_service.dart';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'routes/app_router.dart';

import 'firebase_options.dart';

import 'routes/notification_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(
    NotificationService.firebaseMessagingBackgroundHandler,
  );
  await initializeDateFormatting('id_ID', null);

  runApp(const MainApp());
  // FCMService().initialize(); // setelah runApp
  final user = FirebaseAuth.instance.currentUser;

  if (user != null) {
    final token = await user.getIdToken(true);

    // debugPrint('FIREBASE ID TOKEN: $token');
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ShopFlutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      routerConfig: appRouter,
    );
  }
}
