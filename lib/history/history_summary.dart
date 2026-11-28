// Perhitungan rekap bulanan Riwayat Transaksi. Tanpa Flutter/Firebase.
import '../models.dart';

/// Total pemasukan dan pengeluaran bulan terpilih.
class MonthlyTotals {
  final int income;
  final int expense;

  const MonthlyTotals({required this.income, required this.expense});

  /// Surplus = pemasukan - pengeluaran.
  int get net => income - expense;
}

/// Hitung total bulanan dari [transactions].
///
/// Transfer dihitung hanya bila [selectedWalletId] diisi:
/// transfer masuk ke dompet terpilih jadi pemasukan, transfer keluar jadi
/// pengeluaran. Transfer tanpa arah atau bukan milik dompet terpilih diabaikan.
MonthlyTotals monthlyTotals(
  List<HistCuanTransaction> transactions, {
  required String? selectedWalletId,
}) {
  int income = 0;
  int expense = 0;

  for (final t in transactions) {
    if (t.type == TxType.income) {
      income += t.amount;
      continue;
    }

    if (t.type == TxType.expense) {
      expense += t.amount;
      continue;
    }

    if (t.type == TxType.transfer) {
      if (selectedWalletId == null) continue;
      if (t.walletId != selectedWalletId) continue;

      if (t.direction == 'in') {
        income += t.amount;
      } else if (t.direction == 'out') {
        expense += t.amount;
      }
    }
  }

  return MonthlyTotals(income: income, expense: expense);
}
