import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'routes/app_router.dart';

import 'cuanlist_db.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  try {
    final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: 'tes@cuanlist.com',
      password: 'tes12345',
    );
    await CuanlistDb().bootstrapUser(
      uid: cred.user!.uid,
      email: 'tes@cuanlist.com',
      name: 'Tes',
    );
    debugPrint('SMOKE TEST BERHASIL: ${cred.user!.uid}');
  } catch (e) {
    debugPrint('SMOKE TEST GAGAL: $e');
  }
  runApp(const MainApp());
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
