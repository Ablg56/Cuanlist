import 'package:flutter/foundation.dart';

import 'services/notification_service.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:rxdart/rxdart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';

class InsufficientBalance implements Exception {
  final int balance;
  final int needed;
  InsufficientBalance(this.balance, this.needed);
  @override
  String toString() =>
      'Saldo tidak cukup (saldo: $balance, dibutuhkan: $needed)';
}

/// Lapisan akses data Cuanlist. Semua perubahan saldo dilakukan atomik
/// (runTransaction) bersama pencatatan transaksinya.
class CuanlistDb {
  CuanlistDb({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  // ---------------------------------------------------------- referensi
  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _transaction =>
      _db.collection('TRANSAKSI');
  CollectionReference<Map<String, dynamic>> get _transfer =>
      _db.collection('TRANSFER');
  CollectionReference<Map<String, dynamic>> get _wallets =>
      _db.collection('wallets');
  CollectionReference<Map<String, dynamic>> get _invites =>
      _db.collection('invitations');
  CollectionReference<Map<String, dynamic>> get _reminderArchive =>
      _db.collection('reminder_notification_archive');
  CollectionReference<Map<String, dynamic>> _cats(String uid) =>
      _users.doc(uid).collection('categories');
  CollectionReference<Map<String, dynamic>> _reminders(String uid) =>
      _users.doc(uid).collection('reminders');
  CollectionReference<Map<String, dynamic>> _personalNotification(String uid) =>
      _users.doc(uid).collection('notification');
  CollectionReference<Map<String, dynamic>> _txs(String walletId) =>
      _wallets.doc(walletId).collection('transactions');
  // CollectionReference<Map<String, dynamic>> _histxs(String walletId) =>
  //     _db.collection('TRANSAKSI');

  static int _effect(String type, String? direction, int amount) {
    if (type == TxType.income) return amount;
    if (type == TxType.expense) return -amount;
    return direction == 'in' ? amount : -amount;
  }

  // =============================================================== USER
  /// Panggil sekali setelah registrasi Firebase Auth berhasil.
  /// Membuat profil, dompet bawaan "Tunai", dan kategori awal.
  Future<void> bootstrapUser({
    required String uid,
    required String email,
    String? name,
  }) async {
    final userRef = _users.doc(uid);
    final snap = await userRef.get();

    // Dianggap sudah di-bootstrap hanya kalau field createdAt ada.
    // Dokumen yang baru berisi fcmToken (dari saveFCMToken) belum dihitung.
    if (snap.exists && snap.data()?['createdAt'] != null) return;

    final batch = _db.batch();
    batch.set(
      userRef,
      {
        'name': name ?? email.split('@').first,
        'email': email.toLowerCase(),
        'createdAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true), // jangan menimpa fcmToken yang sudah ada
    );

    batch.set(_wallets.doc(), _walletMap(uid, 'Tunai', WalletType.cash, 0));

    // (nama, jenis, kunci ikon). Kunci harus ada di kIkonKategori.
    const defaults = <(String, String, String)>[
      ('Makanan', TxType.expense, 'restaurant'),
      ('Transportasi', TxType.expense, 'car'),
      ('Tagihan', TxType.expense, 'bolt'),
      ('Hiburan', TxType.expense, 'shopping'),
      ('Uang saku', TxType.income, 'payments'),
      ('Gaji', TxType.income, 'work'),
      ('Isi Saldo', TxType.income, 'payments'),
      ('Tarik Saldo', TxType.expense, 'payments'),
    ];
    for (final (n, t, i) in defaults) {
      batch.set(_cats(uid).doc(), {'name': n, 'type': t, 'icon': i});
    }
    await batch.commit();
  }

  // ============================================================ WALLET
  Map<String, dynamic> _walletMap(
    String uid,
    String name,
    String type,
    int balance, {
    bool? isCollab = false,
    String? accountNumber,
  }) => {
    'name': name.trim(),
    'accountNumber': accountNumber?.trim(),
    'type': type,
    'balance': balance,
    'ownerId': uid,
    'members': {uid: Role.owner},
    'memberIds': [uid],
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
    'isCollab': isCollab,
  };

  Future<String> createWallet({
    required String uid,
    required String name,
    required String type,
    int initialBalance = 0,
    String? accountNumber,
    bool? isCollab,
  }) async {
    if (name.trim().isEmpty) throw ArgumentError('Nama dompet wajib diisi');
    if (initialBalance < 0) throw ArgumentError('Saldo tidak boleh negatif');
    final ref = await _wallets.add(
      _walletMap(uid, name, type, initialBalance, accountNumber: accountNumber),
    );
    return ref.id;
  }

  /// Hanya pemilik. Saldo tidak diubah di sini (berubah lewat transaksi).
  Future<void> updateWallet(
    String walletId, {
    String? name,
    String? type,
    String? accountNumber,
    bool? isCollab,
  }) {
    return _wallets.doc(walletId).update({
      if (name != null) 'name': name.trim(),
      if (type != null) 'type': type,
      if (accountNumber != null) 'accountNumber': accountNumber.trim(),
      if (isCollab != null) 'isCollab': isCollab,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Hanya pemilik. Hapus dompet:
  /// - pemasukan/pengeluaran dompet ini ikut dihapus;
  /// - transfer TIDAK hilang: sisi dompet lawan dipertahankan sebagai
  ///   pemasukan "Isi Saldo" (dompet asal dihapus) atau pengeluaran
  ///   "Tarik Saldo" (dompet tujuan dihapus), memakai kategori sistem
  ///   milik pembuat transfer (dibuat otomatis bila belum ada).
  /// Saldo dompet lawan tidak berubah: uangnya sudah pindah saat transfer.
  Future<void> deleteWallet(String walletId) async {
    /// "<awalan> <nama dompet> - <catatan lama>", maksimal 100 karakter.
    String ket(String awalan, Object? namaDompet, Object? catatanLama) {
      final nama = namaDompet is String ? namaDompet.trim() : '';
      final catatan = catatanLama is String ? catatanLama.trim() : '';
      final dasar = '$awalan ${nama.isEmpty ? 'dompet yang dihapus' : nama}';
      final hasil = catatan.isEmpty ? dasar : '$dasar - $catatan';
      return hasil.length > 100 ? hasil.substring(0, 100) : hasil;
    }

    final txSnap = await _transaction
        .where('WALLET_ID', isEqualTo: walletId)
        .get();
    final asSource = await _transfer
        .where('WALLET_ID_SUMBER', isEqualTo: walletId)
        .get();
    final asTarget = await _transfer
        .where('WALLET_ID_TUJUAN', isEqualTo: walletId)
        .get();

    // Tiap grup dieksekusi dalam batch yang sama (tidak terpisah).
    final groups = <List<void Function(WriteBatch)>>[];
    final kategoriCache = <String, ({String? id, String icon})>{};

    /// Cari kategori sistem milik [uid]; buat bila belum ada. Bila gagal
    /// dibaca (mis. tanpa izin), transaksi tetap dibuat tanpa KATEGORI_ID.
    Future<({String? id, String icon})> kategoriSistem(
      String? uid,
      String nama,
      String jenis,
    ) async {
      const ikon = 'payments';
      if (uid == null) return (id: null, icon: ikon);
      final key = '$uid|$nama';
      final cached = kategoriCache[key];
      if (cached != null) return cached;
      try {
        final snap = await _cats(uid).where('name', isEqualTo: nama).get();
        final cocok = snap.docs
            .where((d) => d.data()['type'] == jenis)
            .firstOrNull;
        if (cocok != null) {
          final icon = (cocok.data()['icon'] as String?) ?? ikon;
          return kategoriCache[key] = (id: cocok.id, icon: icon);
        }
        final ref = _cats(uid).doc();
        groups.add([
          (b) => b.set(ref, {'name': nama, 'type': jenis, 'icon': ikon}),
        ]);
        return kategoriCache[key] = (id: ref.id, icon: ikon);
      } catch (_) {
        return (id: null, icon: ikon);
      }
    }

    /// Ubah satu dokumen TRANSFER menjadi transaksi di dompet lawan,
    /// lalu hapus dokumen TRANSFER-nya (satu grup, satu batch).
    Future<void> konversi(
      QueryDocumentSnapshot<Map<String, dynamic>> d, {
      required bool dompetIniAsal,
    }) async {
      final m = d.data();
      final lawan =
          m[dompetIniAsal ? 'WALLET_ID_TUJUAN' : 'WALLET_ID_SUMBER'] as String?;
      final write = <void Function(WriteBatch)>[];

      if (lawan != null && lawan != walletId) {
        final masuk = dompetIniAsal; // asal dihapus -> tujuan dapat pemasukan
        final nama = masuk ? 'Isi Saldo' : 'Tarik Saldo';
        final kat = await kategoriSistem(
          m['USER_ID'] as String?,
          nama,
          masuk ? TxType.income : TxType.expense,
        );
        final ref = _transaction.doc();
        write.add(
          (b) => b.set(ref, {
            'TRANSAKSI_ID': ref.id,
            'USER_ID': m['USER_ID'],
            'WALLET_ID': lawan,
            'WALLET_NAMA':
                m[masuk ? 'WALLET_TUJUAN_NAMA' : 'WALLET_SUMBER_NAMA'],
            'KATEGORI_ID': kat.id,
            'KATEGORI_NAMA': nama,
            'KATEGORI_ICON': kat.icon,
            'ALUR': masuk ? 'MASUK' : 'KELUAR',
            'NOMINAL': m['NOMINAL'],
            'TANGGAL': m['TANGGAL'],
            'KETERANGAN': masuk
                ? ket('Dari', m['WALLET_SUMBER_NAMA'], m['KETERANGAN'])
                : ket('Ke', m['WALLET_TUJUAN_NAMA'], m['KETERANGAN']),
          }),
        );
      }
      write.add((b) => b.delete(d.reference));
      groups.add(write);
    }

    for (final d in txSnap.docs) {
      groups.add([(b) => b.delete(d.reference)]);
    }
    for (final d in asSource.docs) {
      await konversi(d, dompetIniAsal: true);
    }
    for (final d in asTarget.docs) {
      await konversi(d, dompetIniAsal: false);
    }

    // Commit bertahap (batas Firestore 500 operasi per batch).
    var batch = _db.batch();
    var count = 0;
    Future<void> flush() async {
      if (count == 0) return;
      await batch.commit();
      batch = _db.batch();
      count = 0;
    }

    for (final g in groups) {
      if (count + g.length > 400) await flush();
      for (final w in g) {
        w(batch);
      }
      count += g.length;
    }
    await flush();

    // Dompet dihapus paling akhir.
    await _wallets.doc(walletId).delete();
  }

  Stream<List<Wallet>> watchWallets(String uid) => _wallets
      .where('memberIds', arrayContains: uid)
      .snapshots()
      .map(
        (s) => s.docs.map(Wallet.fromDoc).toList()
          ..sort(
            (a, b) => (a.createdAt ?? DateTime(0)).compareTo(
              b.createdAt ?? DateTime(0),
            ),
          ),
      );
  Stream<List<AppNotification>> watchNotif(String uid) =>
      _personalNotification(uid).snapshots().map(
        (s) => s.docs.map(AppNotification.fromDoc).toList()
          ..sort(
            (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
              a.createdAt ?? DateTime(0), // Diurutkan dari yang terbaru
            ),
          ),
      );

  Future<void> updateStatusNotif(String uid, String nUid) async {
    await _personalNotification(uid)
        .doc(nUid)
        .update({'isRead': 'readed', 'readAt': FieldValue.serverTimestamp()});
  }

  Future<void> updateNotifStatusFromData(
    String uid,
    Map<String, dynamic> data,
  ) async {
    final type = data['type']?.toString();

    if (type == null) return;

    final notifRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('notification');

    Query query = notifRef.where('type', isEqualTo: type);

    if (type == 'invitation') {
      final invitationId = data['invitationId']?.toString();

      if (invitationId == null) return;

      query = query.where('iDDetail', isEqualTo: invitationId);
    } else if (type == 'history') {
      final transactionId = data['transactionId']?.toString();

      if (transactionId == null) return;

      query = query.where('iDDetail', isEqualTo: transactionId);
    } else if (type == 'reminder') {
      final archiveId = data['archiveId']?.toString();

      if (archiveId == null) return;

      query = query.where('archiveId', isEqualTo: archiveId);
    } else {
      return;
    }

    final snapshot = await query.limit(1).get();

    if (snapshot.docs.isEmpty) {
      return;
    }

    final doc = snapshot.docs.first;

    await doc.reference.update({
      'isRead': 'readed',
      'readAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Wallet?> notifHistory(String transactionId) async {
    var doc = await _transaction.doc(transactionId).get();
    var data = doc.data();
    if (!doc.exists || data == null || data['WALLET_ID'] == null) {
      doc = await _transaction.doc(transactionId).get();
      data = doc.data();
    }

    if (!doc.exists || data == null) return null;

    final walletId = data['WALLET_ID'] as String?;

    if (walletId == null || walletId.isEmpty) {
      return null;
    }
    return getWalletById(walletId);
  }

  Future<User?> notifInvitation(String uid) async {
    final doc = await _invites.doc(uid).get();
    if (!doc.exists) return null;
    final invitationDetail = Invitation.fromDoc(doc);

    return getUserByUid(invitationDetail.invitedBy);
  }

  Future<List<WalletMember>> getWalletMembers(String walletId) async {
    // 1. Ambil dokumen wallet
    final walletDoc = await _wallets.doc(walletId).get();

    if (!walletDoc.exists) return [];

    final data = walletDoc.data()!;

    // 2. Ambil daftar UID anggota
    final memberIds = List<String>.from(data['memberIds'] ?? []);

    // 3. Ambil daftar role anggota
    final members = Map<String, dynamic>.from(data['members'] ?? {});

    // 4. Ambil seluruh data user secara bersamaan
    final results = await Future.wait(
      memberIds.map((uid) async {
        final user = await getUserByUid(uid);

        if (user == null) return null;

        // 5. Gabungkan data user dengan role
        return WalletMember(
          uid: uid,
          user: user,
          role: members[uid] ?? 'editor',
        );
      }),
    );

    // 6. Hilangkan user yang tidak ditemukan
    return results.whereType<WalletMember>().toList();
  }

  Future<User?> getUserByUid(String uid) async {
    final doc = await _users.doc(uid).get();

    if (!doc.exists) return null;

    return User.fromDoc(doc);
  }

  // ========================================================== CATEGORY
  Stream<List<CuanCategory>> watchCategories(String uid, {String? type}) {
    Query<Map<String, dynamic>> q = _cats(uid);
    if (type != null) q = q.where('type', isEqualTo: type);
    return q.snapshots().map(
      (s) =>
          s.docs.map(CuanCategory.fromDoc).toList()
            ..sort((a, b) => a.name.compareTo(b.name)),
    );
  }

  Future<String> addCategory(String uid, CuanCategory c) async =>
      (await _cats(uid).add(c.toMap())).id;

  Future<void> updateCategory(String uid, CuanCategory c) =>
      _cats(uid).doc(c.id).update(c.toMap());

  /// Transaksi lama tetap aman karena menyimpan snapshot nama kategori.
  Future<void> deleteCategory(String uid, String categoryId) =>
      _cats(uid).doc(categoryId).delete();

  // =========================================================== REMINDER
  Stream<List<Reminder>> watchReminders(String uid) =>
      _reminders(uid)
          .snapshots()
          .map((s) => s.docs.map(Reminder.fromDoc).toList());

  Future<Reminder?> getReminderById(String archiveId) async {
    final doc = await _db
        .collection('reminder_notification_archive')
        .doc(archiveId)
        .get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return Reminder.fromDoc(doc);
  }

  Future<String> addReminder(String uid, Reminder r) async {
    if (r.name.trim().isEmpty) throw ArgumentError('Nama tagihan wajib diisi');
    if (r.dayOfMonth < 1 || r.dayOfMonth > 31)
      throw ArgumentError('Tanggal 1-31');
    return (await _reminders(uid)
            .add({...r.toMap(), 'createdAt': FieldValue.serverTimestamp()}))
        .id;
  }

  Future<void> updateReminderArchive(String uid, Reminder r) =>
      _reminderArchive.doc(uid).update(r.toMap());

  Future<void> updateReminder(String uid, Reminder r) =>
      _reminders(uid).doc(r.id).update(r.toMap());

  Future<void> deleteReminder(String uid, String reminderId) =>
      _reminders(uid).doc(reminderId).delete();

  /// Bayar tagihan: mencatat pengeluaran dari dompet & kategori pada reminder.
  /// [amount] wajib diisi bila reminder tidak punya nominal perkiraan.
  Future<void> payReminder({
    required String uid,
    required Reminder reminder,
    int? amount,
    DateTime? date,
  }) {
    final nominal = amount ?? reminder.amount;
    if (nominal == null) throw ArgumentError('Nominal belum diisi');
    return addTransaction(
      uid: uid,
      walletId: reminder.walletId,
      type: TxType.expense,
      amount: nominal,
      date: date ?? DateTime.now(),
      categoryId: reminder.categoryId,
      categoryName: reminder.categoryName,
      note: reminder.name,
    );
  }

  // ===================================================== TRANSACTIONS
  /// Catat pemasukan / pengeluaran + update saldo secara atomik.
  Future<void> addTransaction({
    required String uid,
    required String walletId,
    required String type, // income | expense
    required int amount,
    required DateTime date,
    String? categoryId,
    String? categoryName,
    String note = '',
  }) async {
    if (type != TxType.income && type != TxType.expense) {
      throw ArgumentError('Gunakan transfer() untuk top up antar dompet');
    }
    if (amount <= 0) throw ArgumentError('Nominal harus lebih dari 0');

    final wRef = _wallets.doc(walletId);
    final tRef = _txs(walletId).doc();

    await _db.runTransaction((t) async {
      final w = await t.get(wRef);
      if (!w.exists) throw StateError('Dompet tidak ditemukan');
      final balance = (w['balance'] as num).toInt();
      final next = balance + _effect(type, null, amount);
      if (next < 0) throw InsufficientBalance(balance, amount);

      t.update(wRef, {
        'balance': next,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      t.set(tRef, {
        'walletId': walletId,
        'type': type,
        'amount': amount,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'date': Timestamp.fromDate(date),
        'note': note.trim(),
        'createdBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Top up / pindah saldo antar dompet. Dua dokumen (keluar & masuk) dengan
  /// transferId sama, dan dua saldo diperbarui dalam satu transaksi.
  Future<void> transfer({
    required String uid,
    required String fromWalletId,
    required String toWalletId,
    required int amount,
    required DateTime date,
    String note = '',
  }) async {
    if (amount <= 0) throw ArgumentError('Nominal harus lebih dari 0');
    if (fromWalletId == toWalletId)
      throw ArgumentError('Dompet sumber dan tujuan sama');

    final transferId = _wallets.doc().id;
    final fromRef = _wallets.doc(fromWalletId);
    final toRef = _wallets.doc(toWalletId);
    final outRef = _txs(fromWalletId).doc('${transferId}_out');
    final inRef = _txs(toWalletId).doc('${transferId}_in');

    await _db.runTransaction((t) async {
      final from = await t.get(fromRef);
      final to = await t.get(toRef);
      if (!from.exists || !to.exists)
        throw StateError('Dompet tidak ditemukan');

      final fromBal = (from['balance'] as num).toInt();
      final toBal = (to['balance'] as num).toInt();
      if (fromBal < amount) throw InsufficientBalance(fromBal, amount);

      final stamp = FieldValue.serverTimestamp();
      t.update(fromRef, {'balance': fromBal - amount, 'updatedAt': stamp});
      t.update(toRef, {'balance': toBal + amount, 'updatedAt': stamp});

      Map<String, dynamic> side(String wId, String dir, String counter) => {
        'walletId': wId,
        'type': TxType.transfer,
        'direction': dir,
        'counterWalletId': counter,
        'transferId': transferId,
        'amount': amount,
        'categoryId': null,
        'categoryName': null,
        'date': Timestamp.fromDate(date),
        'note': note.trim(),
        'createdBy': uid,
        'createdAt': stamp,
      };
      t.set(outRef, side(fromWalletId, 'out', toWalletId));
      t.set(inRef, side(toWalletId, 'in', fromWalletId));
    });
  }

  /// Ubah pemasukan/pengeluaran (dompet & tipe tidak berubah). Saldo disesuaikan.
  Future<void> updateTransaction(
    CuanTransaction old, {
    required int amount,
    required DateTime date,
    String? categoryId,
    String? categoryName,
    String? note,
  }) async {
    if (old.isTransfer)
      throw ArgumentError('Transfer tidak dapat diedit; hapus lalu buat ulang');
    if (amount <= 0) throw ArgumentError('Nominal harus lebih dari 0');

    final wRef = _wallets.doc(old.walletId);
    final tRef = _txs(old.walletId).doc(old.id);

    await _db.runTransaction((t) async {
      final w = await t.get(wRef);
      final balance = (w['balance'] as num).toInt();
      final next =
          balance -
          _effect(old.type, null, old.amount) +
          _effect(old.type, null, amount);
      if (next < 0) throw InsufficientBalance(balance, amount);

      t.update(wRef, {
        'balance': next,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      t.update(tRef, {
        'amount': amount,
        'date': Timestamp.fromDate(date),
        'categoryId': categoryId,
        'categoryName': categoryName,
        'note': (note ?? old.note).trim(),
      });
    });
  }

  /// Hapus transaksi dan kembalikan pengaruhnya pada saldo.
  /// Untuk transfer, kedua sisi dihapus sekaligus.
  Future<void> deleteTransaction(CuanTransaction tx) async {
    final wRef = _wallets.doc(tx.walletId);
    final tRef = _txs(tx.walletId).doc(tx.id);

    DocumentReference<Map<String, dynamic>>? cwRef;
    DocumentReference<Map<String, dynamic>>? ctRef;
    String? counterDir;
    if (tx.isTransfer) {
      counterDir = tx.direction == 'out' ? 'in' : 'out';
      cwRef = _wallets.doc(tx.counterWalletId);
      ctRef = _txs(tx.counterWalletId!).doc('${tx.transferId}_$counterDir');
    }

    await _db.runTransaction((t) async {
      final w = await t.get(wRef);
      final cw = cwRef == null ? null : await t.get(cwRef);

      final next = (w['balance'] as num).toInt() - tx.signedAmount;
      if (next < 0)
        throw InsufficientBalance((w['balance'] as num).toInt(), tx.amount);
      t.update(wRef, {
        'balance': next,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      t.delete(tRef);

      if (cw != null && cw.exists) {
        final cNext =
            (cw['balance'] as num).toInt() -
            _effect(TxType.transfer, counterDir, tx.amount);
        if (cNext < 0) {
          throw InsufficientBalance((cw['balance'] as num).toInt(), tx.amount);
        }
        t.update(cwRef!, {
          'balance': cNext,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        t.delete(ctRef!);
      }
    });
  }

  /// Riwayat transaksi. [walletIds] maksimal 30 (batas whereIn Firestore).
  /// Pencarian teks ("Cari transaksi...") difilter di sisi klien.
  Stream<List<CuanTransaction>> watchTransactions({
    required List<String> walletIds,
    String? type,
    DateTime? from,
    DateTime? to,
    int limit = 100,
  }) {
    if (walletIds.isEmpty) return Stream.value(const []);
    return _txQuery(
      walletIds,
      type: type,
      from: from,
      to: to,
      limit: limit,
    ).snapshots().map((s) => s.docs.map(CuanTransaction.fromDoc).toList());
  }

  Stream<List<HistCuanTransaction>> watchHistTransactions({
    required List<String> walletIds,
    String? type,
    DateTime? from,
    DateTime? to,
    int limit = 100,
  }) {
    if (walletIds.isEmpty) {
      return Stream.value([]);
    }

    final showRegular =
        type == null || type == TxType.income || type == TxType.expense;

    final showTransfer = type == null || type == TxType.transfer;

    final transactionStream = showRegular
        ? _db
              .collection('TRANSAKSI')
              .where('WALLET_ID', whereIn: walletIds)
              .snapshots()
        : Stream.value(null);

    final transferStream = showTransfer
        ? _db
              .collection('TRANSFER')
              .where(
                Filter.or(
                  Filter('WALLET_ID_SUMBER', whereIn: walletIds),
                  Filter('WALLET_ID_TUJUAN', whereIn: walletIds),
                ),
              )
              .snapshots()
        : Stream.value(null);

    return Rx.combineLatest2(transactionStream, transferStream, (
      QuerySnapshot<Map<String, dynamic>>? txSnap,
      QuerySnapshot<Map<String, dynamic>>? transferSnap,
    ) {
      final result = <HistCuanTransaction>[];

      if (txSnap != null) {
        for (final doc in txSnap.docs) {
          final data = doc.data();

          final txType = data['ALUR'] == 'MASUK'
              ? TxType.income
              : TxType.expense;

          final date = (data['TANGGAL'] as Timestamp).toDate();
          final String jam =
              '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} WIB';

          if (from != null && date.isBefore(from)) continue;
          if (to != null && !date.isBefore(to)) continue;

          if (type != null && txType != type) continue;

          result.add(
            HistCuanTransaction(
              id: doc.id,
              walletId: data['WALLET_ID'] as String,
              type: txType,
              amount: (data['NOMINAL'] as num).toInt(),
              date: date,
              createdBy: data['USER_ID'] as String,
              categoryId: data['KATEGORI_ID'] as String?,
              categoryName: data['KATEGORI_NAMA'] as String,
              note: data['KETERANGAN'] as String? ?? '',
              time: jam,
            ),
          );
        }
      }

      if (transferSnap != null) {
        for (final doc in transferSnap.docs) {
          final data = doc.data();

          final fromId = data['WALLET_ID_SUMBER'] as String;
          final toId = data['WALLET_ID_TUJUAN'] as String;
          final date = (data['TANGGAL'] as Timestamp).toDate();
          final amount = (data['NOMINAL'] as num).toInt();

          if (from != null && date.isBefore(from)) continue;
          if (to != null && !date.isBefore(to)) continue;

          final isFromSelected = walletIds.contains(fromId);
          final isToSelected = walletIds.contains(toId);
          final String jam =
              '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} WIB';

          // Kedua dompet dipilih: tampilkan transfer satu kali.
          if (isFromSelected && isToSelected) {
            result.add(
              HistCuanTransaction(
                categoryName: data['KATEGORI_NAMA'] ?? 'Umum',
                id: doc.id,
                walletId: fromId,
                type: TxType.transfer,
                amount: amount,
                date: date,
                createdBy: data['USER_ID'] as String,
                direction: 'out',
                counterWalletId: toId,
                transferId: doc.id,
                note: data['KETERANGAN'] as String? ?? '',
                time: jam,
              ),
            );
          } else {
            // Hanya dompet sumber yang dipilih.
            final String jam =
                '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')} WIB';
            if (isFromSelected) {
              result.add(
                HistCuanTransaction(
                  categoryName: data['KATEGORI_NAMA'] ?? 'Umum',
                  id: '${doc.id}_out',
                  walletId: fromId,
                  type: TxType.transfer,
                  amount: amount,
                  date: date,
                  createdBy: data['USER_ID'] as String,
                  direction: 'out',
                  counterWalletId: toId,
                  transferId: doc.id,
                  note: data['KETERANGAN'] as String? ?? '',
                  time: jam,
                ),
              );
            }

            // Hanya dompet tujuan yang dipilih.
            if (isToSelected) {
              result.add(
                HistCuanTransaction(
                  id: '${doc.id}_in',
                  walletId: toId,
                  type: TxType.transfer,
                  amount: amount,
                  date: date,
                  createdBy: data['USER_ID'] as String,
                  direction: 'in',
                  counterWalletId: fromId,
                  transferId: doc.id,
                  note: data['KETERANGAN'] as String? ?? '',
                  time: jam,
                  categoryName: data['KATEGORI_NAMA'] ?? 'Umum',
                ),
              );
            }
          }
        }
      }

      result.sort((a, b) => b.date.compareTo(a.date));

      return result.take(limit).toList();
    });
  }

  Query<Map<String, dynamic>> _txQuery(
    List<String> walletIds, {
    String? type,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) {
    Query<Map<String, dynamic>> q = _db
        .collectionGroup('transactions')
        .where('walletId', whereIn: walletIds);
    if (type != null) q = q.where('type', isEqualTo: type);
    if (from != null)
      q = q.where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from));
    if (to != null) q = q.where('date', isLessThan: Timestamp.fromDate(to));
    q = q.orderBy('date', descending: true);
    if (limit != null) q = q.limit(limit);
    return q;
  }

  Query<Map<String, dynamic>> _hisrtxQuery(
    List<String> walletIds, {
    String? type,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) {
    Query<Map<String, dynamic>> q = _db
        .collection('TRANSAKSI')
        .where('walletId', whereIn: walletIds);
    if (type != null) q = q.where('type', isEqualTo: type);
    if (from != null)
      q = q.where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(from));
    if (to != null) q = q.where('date', isLessThan: Timestamp.fromDate(to));
    q = q.orderBy('date', descending: true);
    if (limit != null) q = q.limit(limit);
    return q;
  }

  // =============================================================== LAPORAN
  /// Laporan arus kas. Transfer antar dompet TIDAK dihitung sebagai
  /// pemasukan/pengeluaran. [categoryId] difilter di sisi klien.
  Future<CashflowReport> buildReport({
    required List<String> walletIds,
    required DateTime from,
    required DateTime to, // eksklusif
    String? categoryId,
  }) async {
    final all = <CuanTransaction>[];
    for (var i = 0; i < walletIds.length; i += 30) {
      final chunk = walletIds.sublist(
        i,
        i + 30 > walletIds.length ? walletIds.length : i + 30,
      );
      final snap = await _txQuery(chunk, from: from, to: to).get();
      all.addAll(snap.docs.map(CuanTransaction.fromDoc));
    }

    final txs =
        all
            .where((t) => !t.isTransfer)
            .where((t) => categoryId == null || t.categoryId == categoryId)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    var income = 0, expense = 0;
    final byCat = <String, int>{};
    final byDay = <DateTime, int>{};
    for (final t in txs) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      byDay[day] = (byDay[day] ?? 0) + t.signedAmount;
      if (t.type == TxType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
        final key = t.categoryName ?? 'Tanpa kategori';
        byCat[key] = (byCat[key] ?? 0) + t.amount;
      }
    }
    return CashflowReport(
      income: income,
      expense: expense,
      expenseByCategory: byCat,
      netByDay: byDay,
      transactions: txs,
    );
  }

  /// Isi file CSV untuk tombol "Unduh Laporan (CSV)".
  String toCsv(
    List<CuanTransaction> txs, {
    Map<String, String> walletNames = const {},
  }) {
    String esc(String s) => '"${s.replaceAll('"', '""')}"';
    final b = StringBuffer(
      'Tanggal,Dompet,Jenis,Kategori,Nominal,Keterangan\n',
    );
    for (final t in txs) {
      final d = t.date;
      final date =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      b.writeln(
        [
          date,
          esc(walletNames[t.walletId] ?? t.walletId),
          t.type,
          esc(t.categoryName ?? ''),
          t.signedAmount,
          esc(t.note),
        ].join(','),
      );
    }
    return b.toString();
  }

  // ============================================================ KOLABORASI
  Future<Invitation?> getInvitation(String invitationId) async {
    final doc = await _invites.doc(invitationId).get();

    if (!doc.exists) return null;

    return Invitation.fromDoc(doc);
  }

  Future<Wallet?> getWalletById(String walletId) async {
    final doc = await _wallets.doc(walletId).get();

    if (!doc.exists) return null;

    return Wallet.fromDoc(doc);
  }

  Future<void> acceptInvitationById({
    required String invitationId,
    required String walletId,
    required String uid,
    required String email,
  }) async {
    final invitationRef = _invites.doc(invitationId);
    final walletRef = _wallets.doc(walletId);
    final userRef = _users.doc(uid);

    await _db.runTransaction((transaction) async {
      final invitationSnap = await transaction.get(invitationRef);
      final walletSnap = await transaction.get(walletRef);
      final userSnap = await transaction.get(userRef);

      if (!invitationSnap.exists) {
        throw StateError('Undangan tidak ditemukan.');
      }

      if (!walletSnap.exists) {
        throw StateError('Dompet tidak ditemukan.');
      }

      if (!userSnap.exists) {
        throw StateError('Profil pengguna tidak ditemukan.');
      }

      final invitation = invitationSnap.data()!;
      final wallet = walletSnap.data()!;
      final user = userSnap.data()!;

      if (invitation['walletId'] != walletId) {
        throw StateError('Undangan tidak sesuai dengan dompet.');
      }

      if (invitation['status'] != InvitationStatus.pending) {
        throw StateError('Undangan sudah tidak aktif.');
      }

      final invitedEmail = (invitation['inviteeEmail'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      final currentEmail = email.trim().toLowerCase();
      final profileEmail = (user['email'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      if (invitedEmail.isEmpty ||
          invitedEmail != currentEmail ||
          invitedEmail != profileEmail) {
        throw StateError('Email tidak sesuai dengan undangan.');
      }

      final role = invitation['role']?.toString();

      if (role != Role.editor && role != Role.viewer) {
        throw StateError('Role undangan tidak valid.');
      }

      final memberIds = List<String>.from(wallet['memberIds'] ?? []);

      if (memberIds.contains(uid)) {
        throw StateError('Anda sudah menjadi anggota dompet.');
      }

      if (wallet['ownerId'] == uid) {
        throw StateError('Pemilik sudah memiliki akses ke dompet.');
      }

      transaction.update(walletRef, {
        'memberIds': FieldValue.arrayUnion([uid]),
        'members.$uid': role,
        'isCollab': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(invitationRef, {
        'status': InvitationStatus.accepted,
        'acceptedAt': FieldValue.serverTimestamp(),
        'acceptedBy': uid,
      });
    });
  }

  /// Validasi dan tolak undangan.
  Future<void> rejectInvitationById({
    required String invitationId,
    required String walletId,
    required String email,
  }) async {
    final invitationRef = _invites.doc(invitationId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(invitationRef);

      if (!snapshot.exists) {
        throw StateError('Undangan tidak ditemukan.');
      }

      final data = snapshot.data()!;

      if (data['walletId'] != walletId) {
        throw StateError('Undangan tidak sesuai dengan dompet.');
      }

      final invitedEmail = (data['inviteeEmail'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      if (invitedEmail != email.trim().toLowerCase()) {
        throw StateError('Anda tidak berhak menolak undangan ini.');
      }

      if (data['status'] != InvitationStatus.pending) {
        throw StateError('Undangan sudah tidak aktif.');
      }

      transaction.update(invitationRef, {'status': InvitationStatus.rejected});
    });
  }

  static String invitationId(String walletId, String email) =>
      '${walletId}_${email.trim().toLowerCase()}';

  /// Hanya pemilik dompet.

  Future<void> addNotif({
    required String type,
    required String iDDetail,
    required String notifTo,
  }) async {
    final user = await _users.where('email', isEqualTo: notifTo).limit(1).get();

    if (user.docs.isEmpty) return;

    final userId = user.docs.first.id;

    final notifRef = _personalNotification(userId);

    // Cek apakah notifikasi sudah ada
    final existingNotif = await notifRef
        .where('type', isEqualTo: type)
        .where('iDDetail', isEqualTo: iDDetail)
        .limit(1)
        .get();

    if (existingNotif.docs.isNotEmpty) {
      // Jika ada, update notifikasi lama
      await existingNotif.docs.first.reference.update({
        'isRead': 'unread',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      // Jika belum ada, buat notifikasi baru
      await notifRef.add({
        'type': type,
        'iDDetail': iDDetail,
        'isRead': 'unread',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> inviteCollaborator({
    required String uid,
    required String selfEmail,
    required Wallet wallet,
    required String email,
    String role = Role.editor,
  }) async {
    final e = email.trim().toLowerCase();

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      throw ArgumentError('Format email tidak valid');
    }
    // if (e == selfEmail.trim().toLowerCase()) {
    //   throw Exception('Tidak bisa mengundang diri sendiri');
    // }

    final userQuery = await FirebaseFirestore.instance
        .collection('users')
        .where('email', isEqualTo: e)
        .limit(1)
        .get();

    if (userQuery.docs.isNotEmpty) {
      final invitedUserId = userQuery.docs.first.id;

      if (wallet.memberIds.contains(invitedUserId)) {
        throw Exception('User ini sudah menjadi anggota wallet');
      }
    }

    final ref = _invites.doc(invitationId(wallet.id, e));

    await ref.set({
      'walletId': wallet.id,
      'walletName': wallet.name,
      'invitedBy': uid,
      'inviteeEmail': e,
      'role': role,
      'status': InvitationStatus.pending,
      'notificationStatus': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Kirim push notification melalui API Render + FCM
    try {
      await NotificationService.sendInvitationNotification(ref.id);
      await addNotif(type: "invitation", iDDetail: ref.id, notifTo: e);

      // debugPrint('Notifikasi undangan berhasil dikirim melalui FCM');
    } catch (error) {
      // debugPrint('Gagal mengirim notifikasi: $error');
    }
  }

  Future<void> deleteFCMToken(String uid) async {
    await _users.doc(uid).update({'fcmToken': FieldValue.delete()});
  }

  Future<void> saveFCMToken(String uid) async {
    final token = await FirebaseMessaging.instance.getToken();

    if (token == null) return;

    await _users.doc(uid).set({'fcmToken': token}, SetOptions(merge: true));
  }

  Stream<List<Invitation>> watchMyInvitations(String email) => _invites
      .where('inviteeEmail', isEqualTo: email.toLowerCase())
      .where('status', isEqualTo: InvitationStatus.pending)
      .snapshots()
      .map((s) => s.docs.map(Invitation.fromDoc).toList());

  Future<void> acceptInvitation(Invitation inv, String uid) async {
    final invitationRef = _invites.doc(inv.id);
    final walletRef = _wallets.doc(inv.walletId);
    final userRef = _users.doc(uid);

    await _db.runTransaction((transaction) async {
      // Semua dokumen dibaca sebelum melakukan perubahan.
      final invitationSnap = await transaction.get(invitationRef);
      final walletSnap = await transaction.get(walletRef);
      final userSnap = await transaction.get(userRef);

      if (!invitationSnap.exists) {
        throw StateError('Undangan tidak ditemukan.');
      }

      if (!walletSnap.exists) {
        throw StateError('Dompet tidak ditemukan.');
      }

      if (!userSnap.exists) {
        throw StateError('Profil pengguna tidak ditemukan.');
      }

      final invitationData = invitationSnap.data()!;
      final walletData = walletSnap.data()!;
      final userData = userSnap.data()!;

      // Pastikan undangan masih pending.
      if (invitationData['status'] != InvitationStatus.pending) {
        throw StateError('Undangan sudah diproses.');
      }

      // Pastikan undangan sesuai dengan penerima.
      final invitedEmail = (invitationData['inviteeEmail'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      final userEmail = (userData['email'] ?? '')
          .toString()
          .trim()
          .toLowerCase();

      if (invitedEmail.isEmpty || invitedEmail != userEmail) {
        throw StateError('Email pengguna tidak sesuai dengan undangan.');
      }

      // Pastikan role valid.
      final role = invitationData['role']?.toString();

      if (role != Role.editor && role != Role.viewer) {
        throw StateError('Role undangan tidak valid.');
      }

      // Pastikan pengguna belum menjadi anggota.
      final memberIds = List<String>.from(walletData['memberIds'] ?? []);

      if (memberIds.contains(uid)) {
        throw StateError('Pengguna sudah menjadi anggota dompet.');
      }

      // Pastikan pemilik tidak berubah menjadi anggota biasa.
      if (walletData['ownerId'] == uid) {
        throw StateError('Pemilik sudah memiliki akses ke dompet.');
      }

      // Tambahkan anggota.
      transaction.update(walletRef, {
        'memberIds': FieldValue.arrayUnion([uid]),
        'members.$uid': role,
        'isCollab': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Ubah status undangan.
      transaction.update(invitationRef, {
        'status': InvitationStatus.accepted,
        'acceptedAt': FieldValue.serverTimestamp(),
        'acceptedBy': uid,
      });
    });
  }

  Future<void> rejectInvitation(String invitationId) =>
      _invites.doc(invitationId).update({'status': InvitationStatus.rejected});

  Future<void> removeMember({
    required String walletId,
    required String ownerUid,
    required String memberUid,
  }) async {
    final walletRef = _wallets.doc(walletId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(walletRef);

      if (!snapshot.exists) {
        throw StateError('Dompet tidak ditemukan');
      }

      final data = snapshot.data()!;

      if (data['ownerId'] != ownerUid) {
        throw StateError('Hanya pemilik dompet yang dapat menghapus anggota');
      }

      if (memberUid == data['ownerId']) {
        throw StateError('Pemilik dompet tidak dapat dihapus');
      }

      final memberIds = List<String>.from(data['memberIds'] ?? []);

      if (!memberIds.contains(memberUid)) {
        throw StateError('Anggota tidak ditemukan');
      }

      transaction.update(walletRef, {
        'memberIds': FieldValue.arrayRemove([memberUid]),
        'members.$memberUid': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Hanya pemilik.
  Future<void> changeRole(String walletId, String memberUid, String role) =>
      _wallets.doc(walletId).update({'members.$memberUid': role});

  Stream<QuerySnapshot<Map<String, dynamic>>> getBankStream(userId) {
    if (userId.isEmpty) {
      return const Stream.empty();
    }

    return _db
        .collection('wallets')
        .where('memberIds', arrayContains: userId)
        .snapshots();
  }
}
