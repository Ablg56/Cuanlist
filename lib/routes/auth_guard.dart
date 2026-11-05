import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// ChangeNotifier yang mendengarkan [FirebaseAuth.authStateChanges] sehingga
/// go_router dapat memicu ulang redirect saat status login berubah.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream() {
    _subscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  StreamSubscription? _subscription;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// Instance tunggal yang digunakan sebagai [GoRouter.refreshListenable].
final authGuard = GoRouterRefreshStream();
