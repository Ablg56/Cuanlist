import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models.dart';

import '../services/notification_service.dart';
import '../views/wrapper.dart';
import '../views/notification.dart';
import '../views/invitation_detail.dart';
import '../views/reminder_detail.dart';
import '../views/beranda.dart';
import '../views/history_transaksi.dart';
import '../views/dompet.dart';
import '../views/tambah_transaksi.dart';
import '../views/laporan.dart';
import '../views/akun.dart';
import '../views/auth/login.dart';
import '../views/auth/register.dart';
import '../views/auth/forgot_password.dart';
import 'auth_guard.dart';

// Kunci global untuk navigasi ShellRoute
// Hapus garis bawah di depan agar bisa di-import ke file lain
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
// final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/masuk',
  refreshListenable: authGuard,
  redirect: (context, state) {
    final isPublicRoute = [
      '/masuk',
      '/daftar',
      '/lupa-sandi',
    ].contains(state.matchedLocation);

    final isLoggedIn = FirebaseAuth.instance.currentUser != null;

    if (!isLoggedIn && !isPublicRoute) {
      return '/masuk';
    }

    if (isLoggedIn && isPublicRoute) {
      return '/beranda';
    }

    return null;
  },
  routes: [
    // Rute full-screen auth (tanpa bottom nav)
    GoRoute(path: '/masuk', builder: (context, state) => const Login()),
    GoRoute(path: '/daftar', builder: (context, state) => const Register()),
    GoRoute(
      path: '/lupa-sandi',
      builder: (context, state) => const ForgotPassword(),
    ),
    // ShellRoute berfungsi membungkus halaman-halaman yang memiliki BottomNavigationBar
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return Wrapper(child: child);
      },
      routes: [
        GoRoute(
          path: '/beranda',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) => const Beranda(),
        ),
        GoRoute(
          path: '/history-transaksi',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) {
            final walletId =
                state.uri.queryParameters['walletId'] ??
                (state.extra as String?);

            return HistoryTransaksi(
              key: ValueKey(walletId ?? 'all'),
              initialWalletId: walletId,
            );
          },
        ),
        GoRoute(
          name: 'edit-transaksi',
          path: '/tambah-transaksi',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) {
            final extra = state.extra;

            return TambahTransaksi(
              transaction: extra is HistCuanTransaction ? extra : null,
              reminder: extra is Reminder ? extra : null,
            );
          },
        ),
        GoRoute(
          path: '/laporan',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) => const Laporan(),
        ),
        GoRoute(
          path: '/akun',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) => const Akun(),
          routes: [
            GoRoute(
              path: 'dompet',
              builder: (context, state) => const Dompet(),
            ),
          ],
        ),
      ],
    ),

    GoRoute(
      path: '/reminder-detail',
      builder: (context, state) {
        final reminderId = (state.extra as String?) ?? '';
        return ReminderDetailPage(reminderId: reminderId);
      },
    ),
    GoRoute(
      path: '/invitation-detail',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;

        final walletId = extra?['walletId']?.toString();
        final invitationId = extra?['invitationId']?.toString();

        return InvitationDetailView(
          walletId: walletId,
          invitationId: invitationId,
        );
      },
    ),
    GoRoute(
      path: '/notification',
      builder: (context, state) => const NotificationPage(),
    ),

    // GoRoute(
    //   path: '/notification-test',
    //   builder: (context, state) => NotificationService(),
    // ),
  ],
);
