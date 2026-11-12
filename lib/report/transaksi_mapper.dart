// Pemetaan dokumen koleksi TRANSAKSI (format yang ditulis oleh
// tambah_transaksi.dart dan dibaca History) ke model CuanTransaction.
// Fungsi murni: tidak menyentuh UI dan tidak melakukan query.
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models.dart';

/// Konversi satu dokumen `TRANSAKSI` ke [CuanTransaction].
///
/// Mengembalikan `null` bila dokumen tidak valid:
/// - `WALLET_ID` hilang/kosong,
/// - `NOMINAL` hilang atau <= 0,
/// - `TANGGAL` hilang/bukan [Timestamp],
/// - `ALUR` bukan 'MASUK' atau 'KELUAR'.
///
/// Pemanggil bertugas mencetak `debugPrint` untuk dokumen yang dilewati.
CuanTransaction? transaksiFromMap(String id, Map<String, dynamic> m) {
  final walletId = m['WALLET_ID'] as String?;
  if (walletId == null || walletId.isEmpty) return null;

  final alur = m['ALUR'] as String?;
  final String? type = switch (alur) {
    'MASUK' => TxType.income,
    'KELUAR' => TxType.expense,
    _ => null,
  };
  if (type == null) return null;

  final nominal = m['NOMINAL'] as num?;
  if (nominal == null || nominal <= 0) return null;
  final amount = nominal.round();

  final tanggal = m['TANGGAL'];
  if (tanggal is! Timestamp) return null;
  final date = tanggal.toDate();

  return CuanTransaction(
    id: id,
    walletId: walletId,
    type: type,
    amount: amount,
    categoryId: m['KATEGORI_ID'] as String?,
    categoryName: m['KATEGORI_NAMA'] as String?,
    date: date,
    note: m['KETERANGAN'] as String? ?? '',
    createdBy: m['USER_ID'] as String? ?? '',
  );
}
