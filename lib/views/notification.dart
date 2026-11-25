import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

import '../cuanlist_db.dart';
import '../models.dart';
import '../palete/color_palet.dart';
import '../routes/app_router.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final CuanlistDb _db = CuanlistDb();

  final Map<String, Future<User?>> _senderCache = {};
  final Map<String, Future<Wallet?>> _walletCache = {};

  Future<Wallet?> _getwallet(String transactionId) {
    return _walletCache.putIfAbsent(
      transactionId,
      () => _db.notifHistory(transactionId),
    );
  }

  Future<User?> _getSender(String invitationId) {
    return _senderCache.putIfAbsent(
      invitationId,
      () => _db.notifInvitation(invitationId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Notifikasi'),
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(child: Text('Silakan login terlebih dahulu')),
      );
    }
    final String userId = user.uid;

    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight, // #F4F6F8
      appBar: AppBar(
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: ColorsPalet.textPrimary, // #0C2340
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: ColorsPalet.textPrimary,
          onPressed: () {
            context.pop();
          },
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<List<AppNotification>>(
          stream: _db.watchNotif(userId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Gagal memuat notifikasi: ${snapshot.error}'),
              );
            }

            final notifications = snapshot.data ?? [];

            if (notifications.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Belum ada notifikasi',
                      style: TextStyle(
                        fontSize: 16,
                        color: ColorsPalet.readedNotifMain,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                final status = notif.isRead == 'readed';

                // Format tanggal sesuai template
                String formattedDate = '-';
                if (notif.createdAt != null) {
                  final dt = notif.createdAt!;
                  if (status) {
                    // Sudah dibaca: 27 Okt 2026 • 10:30 WIB
                    formattedDate =
                        '${dt.day} ${_bulanSingkat(dt.month)} ${dt.year} • ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} WIB';
                  } else {
                    // Belum dibaca: 27 Okt • 14:20
                    formattedDate =
                        '${dt.day} ${_bulanSingkat(dt.month)} • ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                  }
                }

                IconData notifIcon;
                Color iconBgColor;
                Color iconColor;
                String titleText;
                Widget subtitleWidget;

                if (notif.type == 'invitation') {
                  notifIcon = Icons.group_add;
                  iconColor = status
                      ? ColorsPalet.readedNotifMain
                      : const Color(0xFF10B981);
                  iconBgColor = status
                      ? const Color(0xFFF1F5F9)
                      : const Color(0xFFF0FDF4);
                  titleText = 'Undangan Dompet Bersama';
                  // FutureBuilder untuk nama pengundang dari database
                  subtitleWidget = FutureBuilder<User?>(
                    future: _getSender(notif.iDDetail),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return Text(
                          'Memuat...',
                          style: TextStyle(
                            fontSize: 13,
                            color: status
                                ? ColorsPalet.readedNotifMain
                                : ColorsPalet.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      }
                      final senderName = snap.data?.name ?? 'seseorang';
                      return Text(
                        '$senderName mengundang Anda ke dompet bersama.',
                        style: TextStyle(
                          fontSize: 13,
                          color: status
                              ? ColorsPalet.readedNotifMain
                              : ColorsPalet.textPrimary,
                          fontWeight: status
                              ? FontWeight.normal
                              : FontWeight.w500,
                        ),
                      );
                    },
                  );
                } else if (notif.type == 'transaction') {
                  notifIcon = Icons.receipt_long;
                  iconColor = status
                      ? ColorsPalet.readedNotifMain
                      : const Color(0xFF10B981);
                  iconBgColor = status
                      ? const Color(0xFFF1F5F9)
                      : const Color(0xFFF0FDF4);
                  titleText = 'Transaksi Baru';
                  subtitleWidget = Text(
                    'Seseorang baru saja menambahkan sesuatu',
                    style: TextStyle(
                      fontSize: 13,
                      color: status
                          ? ColorsPalet.readedNotifMain
                          : ColorsPalet.textPrimary,
                      fontWeight: status ? FontWeight.normal : FontWeight.w500,
                    ),
                  );
                } else if (notif.type == 'reminder') {
                  notifIcon = Icons.notifications;
                  iconColor = status
                      ? ColorsPalet.readedNotifMain
                      : const Color(0xFF10B981);
                  iconBgColor = status
                      ? const Color(0xFFF1F5F9)
                      : const Color(0xFFF0FDF4);
                  titleText = 'Jangan Lupa Catat!!';
                  subtitleWidget = Text(
                    'Catat transaksi anda hari ini',
                    style: TextStyle(
                      fontSize: 13,
                      color: status
                          ? ColorsPalet.readedNotifMain
                          : ColorsPalet.textPrimary,
                      fontWeight: status ? FontWeight.normal : FontWeight.w500,
                    ),
                  );
                } else if (notif.type == 'history') {
                  notifIcon = Icons.group_add;
                  iconColor = status
                      ? ColorsPalet.readedNotifMain
                      : const Color(0xFF10B981);
                  iconBgColor = status
                      ? const Color(0xFFF1F5F9)
                      : const Color(0xFFF0FDF4);
                  titleText = 'Catatan baru telah di tambahkan';
                  subtitleWidget = FutureBuilder<Wallet?>(
                    future: _getwallet(notif.iDDetail),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return Text(
                          'Memuat...',
                          style: TextStyle(
                            fontSize: 13,
                            color: status
                                ? ColorsPalet.readedNotifMain
                                : ColorsPalet.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      }
                      final walletName = snap.data?.name ?? 'Anda';
                      return Text(
                        'Ada catatan baru pada dompet $walletName',
                        style: TextStyle(
                          fontSize: 13,
                          color: status
                              ? ColorsPalet.readedNotifMain
                              : ColorsPalet.textPrimary,
                          fontWeight: status
                              ? FontWeight.normal
                              : FontWeight.w500,
                        ),
                      );
                    },
                  );
                } else {
                  notifIcon = Icons.notifications;
                  iconColor = ColorsPalet.textSecondary;
                  iconBgColor = const Color(0xFFF1F5F9);
                  titleText = '';
                  subtitleWidget = const SizedBox.shrink();
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16), // rounded-2xl
                    border: Border.all(
                      color: ColorsPalet.border, // #E2E8F0
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Icon(notifIcon, color: iconColor, size: 20),
                      ),
                    ),
                    title: Text(
                      titleText,
                      style: TextStyle(
                        fontWeight: status
                            ? FontWeight.normal
                            : FontWeight.bold,
                        fontSize: 14,
                        color: status
                            ? ColorsPalet.readedNotifMain
                            : ColorsPalet.textPrimary, // #0C2340
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        subtitleWidget,
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule,
                              size: 12,
                              color: ColorsPalet.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formattedDate,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            // Status dot: hanya untuk belum dibaca
                            if (!status)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    onTap: () async {
                      // final String nUid=notifications[index].toString();
                      // _db.updateStatusNotif(userId, nUid);
                      _db.updateStatusNotif(userId, notif.id);
                      final wlId = notif.iDDetail.split('_').first;
                      if (notif.type == 'invitation') {
                        appRouter.push(
                          '/invitation-detail',
                          extra: {
                            'walletId': wlId,
                            'invitationId': notif.iDDetail,
                          },
                        );
                      } else if (notif.type == 'history') {
                        final wallet = await _getwallet(notif.iDDetail);

                        debugPrint('Wallet ID sebelum navigasi: ${wallet?.id}');

                        if (!mounted) return;

                        if (wallet == null) {
                          debugPrint('Wallet tidak ditemukan!');
                          return;
                        }

                        debugPrint('Mengirim Extra: ${wallet.id}');

                        appRouter.go(
                          Uri(
                            path: '/history-transaksi',
                            queryParameters: {'walletId': wallet.id},
                          ).toString(),
                        );
                      } else if (notif.type == 'reminder') {
                        final reminderId = notif.archiveId;
                        appRouter.push('/reminder-detail', extra: reminderId);
                      }
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _bulanSingkat(int month) {
    const bulans = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return bulans[month - 1];
  }
}
