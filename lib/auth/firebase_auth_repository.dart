import '../services/notification_service.dart';

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_repository.dart';
import '../cuanlist_db.dart';

/// Implementasi [AuthRepository] dengan Firebase Authentication.
class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Pemetaan [FirebaseAuthException] ke pesan [AuthFailure] dalam bahasa
  /// Indonesia. Tidak pernah menampilkan pesan asli exception ke UI.
  static AuthFailure _mapException(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return AuthFailure('Email atau password tidak valid');
        case 'invalid-email':
          return AuthFailure('Format email tidak valid');
        case 'email-already-in-use':
        case 'account-exists-with-different-credential':
          return AuthFailure(
            'Email ini sudah terdaftar dengan metode masuk lain',
          );
        case 'weak-password':
          return AuthFailure('Kata sandi terlalu lemah');
        case 'network-request-failed':
          return AuthFailure('Koneksi internet gagal');
        case 'too-many-requests':
          return AuthFailure('Terlalu banyak percobaan, coba lagi nanti');
        default:
          return AuthFailure('Terjadi kesalahan, coba lagi');
      }
    }
    return AuthFailure('Terjadi kesalahan, coba lagi');
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // bootstrapUser dipanggil setelah login; kegagalan tidak membatalkan login.
      try {
        final user = _auth.currentUser;
        if (user != null) {
          await CuanlistDb().bootstrapUser(
            uid: user.uid,
            email: email.trim(),
            name: user.displayName ?? email.trim().split('@').first,
          );
          await NotificationService.initialize();
          await CuanlistDb().saveFCMToken(user.uid);
        }
      } catch (e, stack) {
        debugPrint(
          'FirebaseAuthRepository.signIn bootstrapUser gagal: $e\n$stack',
        );
      }
    } on FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name);
      try {
        final user = _auth.currentUser;
        if (user != null) {
          await CuanlistDb().bootstrapUser(
            uid: user.uid,
            email: email.trim(),
            name: name,
          );
          await NotificationService.initialize();
          await CuanlistDb().saveFCMToken(user.uid);
        }
      } catch (e, stack) {
        debugPrint(
          'FirebaseAuthRepository.register bootstrapUser gagal: $e\n$stack',
        );
      }
    } on FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    final googleUser = await GoogleSignIn().signIn();
    // Pengguna membatalkan: bukan error, tidak menampilkan pesan.
    if (googleUser == null) {
      return;
    }

    try {
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );
      final userCred = await _auth.signInWithCredential(credential);

      // bootstrapUser setelah login; kegagalan tidak membatalkan login.
      try {
        final user = userCred.user;
        if (user != null) {
          final name = (googleUser.displayName ?? '').isNotEmpty
              ? googleUser.displayName!
              : (user.email ?? '').split('@').first;
          await CuanlistDb().bootstrapUser(
            uid: user.uid,
            email: user.email ?? '',
            name: name,
          );
          await NotificationService.initialize();
          await CuanlistDb().saveFCMToken(user.uid);
        }
      } catch (e, stack) {
        debugPrint(
          'FirebaseAuthRepository.signInWithGoogle bootstrapUser gagal: $e\n$stack',
        );
      }
    } on FirebaseAuthException catch (e) {
      // Jika signInWithCredential gagal setelah Google sukses, bersihkan sesi Google.
      await GoogleSignIn().signOut();
      throw _mapException(e);
    } catch (e, s) {
      debugPrint('FirebaseAuthRepository.signInWithGoogle error: $e\n$s');
      throw AuthFailure('Gagal masuk dengan Google, coba lagi');
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      // user-not-fund tidak dianggap error: layar menampilkan pesan netral.
      if (e.code == 'user-not-found') {
        return;
      }
      throw _mapException(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw _mapException(e);
    }
    // GoogleSignIn signOut tidak boleh menggagalkan signOut Firebase.
    try {
      await GoogleSignIn().signOut();
    } catch (_) {
      // Diabaikan sengaja.
    }
  }
}
