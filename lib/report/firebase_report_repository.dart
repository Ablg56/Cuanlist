import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../cuanlist_db.dart';
import '../models.dart';
import 'report_calc.dart';
import 'report_repository.dart';
import 'transaksi_mapper.dart';

/// Implementasi [ReportRepository] dengan Firebase (Cloud Firestore + Auth).
/// Digunakan pada Tahap 2 (backend). Layar tidak berubah.
///
/// Catatan: transaksi dibaca dari koleksi root `TRANSAKSI` (format yang
/// ditulis `tambah_transaksi.dart` dan dibaca History), bukan dari
/// `wallets/{id}/transactions`.
class FirebaseReportRepository implements ReportRepository {
  final CuanlistDb _db = CuanlistDb();
  final FirebaseFirestore _fs = FirebaseFirestore.instance;

  String? _uid() => FirebaseAuth.instance.currentUser?.uid;

  /// Pemetaan [FirebaseException] ke pesan ramah dalam bahasa Indonesia.
  /// Pesan asli (code dan message lengkap) dicetak lewat [debugPrint] agar
  /// tautan pembuatan indeks terlihat di log.
  static String _mapError(Object error) {
    if (error is FirebaseException) {
      debugPrint(
        'FirebaseReportRepository error: code=${error.code}, message=${error.message}',
      );
      switch (error.code) {
        case 'failed-precondition':
          return 'Indeks database sedang disiapkan, coba lagi beberapa menit lagi';
        case 'permission-denied':
          return 'Anda tidak punya akses ke data ini';
        case 'unavailable':
        case 'network-request-failed':
          return 'Koneksi internet gagal';
        case 'unauthenticated':
          return 'Sesi berakhir, silakan masuk lagi';
        default:
          return 'Gagal memuat laporan, coba lagi';
      }
    }
    debugPrint('FirebaseReportRepository error: $error');
    return 'Gagal memuat laporan, coba lagi';
  }

  @override
  Future<List<Wallet>> loadWallets() async {
    final uid = _uid();
    if (uid == null) {
      throw const ReportFailure('Anda belum login');
    }
    // Stream -> first (satu kali).
    return await _db.watchWallets(uid).first;
  }

  @override
  Future<List<CuanCategory>> loadCategories() async {
    final uid = _uid();
    if (uid == null) {
      throw const ReportFailure('Anda belum login');
    }
    return await _db.watchCategories(uid).first;
  }

  @override
  Future<CashflowReport> loadReport({
    required List<String> walletIds,
    required int year,
    required int month,
    Set<String> categoryIds = const {},
  }) async {
    if (walletIds.isEmpty) {
      return const CashflowReport(
        income: 0,
        expense: 0,
        expenseByCategory: {},
        netByDay: {},
        transactions: [],
      );
    }

    final from = DateTime(year, month, 1, 0, 0, 0);
    final to = DateTime(year, month + 1, 1, 0, 0, 0); // eksklusif

    try {
      final all = <CuanTransaction>[];
      // Batas whereIn Firestore: 30 wallet per query.
      for (var i = 0; i < walletIds.length; i += 30) {
        final chunk = walletIds.sublist(
          i,
          i + 30 > walletIds.length ? walletIds.length : i + 30,
        );
        final snap = await _fs
            .collection('TRANSAKSI')
            .where('WALLET_ID', whereIn: chunk)
            .get();
        for (final doc in snap.docs) {
          final tx = transaksiFromMap(doc.id, doc.data());
          if (tx == null) {
            debugPrint(
              'FirebaseReportRepository: dokumen TRANSAKSI dilewati '
              '(data tidak valid) id=${doc.id} data=${doc.data()}',
            );
            continue;
          }
          all.add(tx);
        }
      }

      // Saring rentang [from, to) di Dart (query tidak memakai indeks/orderBy).
      final inRange = all
          .where((t) => !t.date.isBefore(from) && t.date.isBefore(to))
          .toList();

      return calculateReport(inRange, categoryIds: categoryIds);
    } on FirebaseException catch (e) {
      throw ReportFailure(_mapError(e));
    } catch (e) {
      throw const ReportFailure('Gagal memuat laporan, coba lagi');
    }
  }
}
