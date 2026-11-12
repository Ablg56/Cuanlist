// Perhitungan laporan arus kas dari daftar CuanTransaction.
// Aturannya sama dengan CuanlistDb.buildReport, tetapi fungsi ini murni
// (tanpa Firestore) supaya mudah diuji.
import '../models.dart';

/// Hitung [CashflowReport] dari [txs].
///
/// - Transfer tidak dihitung sebagai pemasukan/pengeluaran.
/// - [categoryIds] bila tidak kosong hanya mengambil transaksi kategori
///   yang termasuk dalam set.
/// - `expenseByCategory` memakai `categoryName`; null/kosong menjadi
///   'Tanpa kategori'.
/// - `netByDay` menjumlahkan `signedAmount` per hari.
/// - `transactions` diurutkan dari yang terbaru.
CashflowReport calculateReport(
  List<CuanTransaction> txs, {
  Set<String> categoryIds = const {},
}) {
  final filtered =
      txs
          .where((t) => !t.isTransfer)
          .where((t) =>
              categoryIds.isEmpty || categoryIds.contains(t.categoryId ?? ''))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  var income = 0;
  var expense = 0;
  final byCategory = <String, int>{};
  final byDay = <DateTime, int>{};

  for (final t in filtered) {
    final day = DateTime(t.date.year, t.date.month, t.date.day);
    byDay[day] = (byDay[day] ?? 0) + t.signedAmount;

    if (t.type == TxType.income) {
      income += t.amount;
    } else {
      expense += t.amount;
      final name = t.categoryName;
      final key = (name == null || name.trim().isEmpty)
          ? 'Tanpa kategori'
          : name;
      byCategory[key] = (byCategory[key] ?? 0) + t.amount;
    }
  }

  return CashflowReport(
    income: income,
    expense: expense,
    expenseByCategory: byCategory,
    netByDay: byDay,
    transactions: filtered,
  );
}
