// Perhitungan murni untuk kartu arus kas. Tanpa dependensi Flutter.

import '../../models.dart';

/// (income - expense) / income * 100, dibulatkan.
/// 0 jika income 0. Negatif berarti defisit.
int surplusPercent(int income, int expense) {
  if (income == 0) return 0;
  return ((income - expense) / income * 100).round();
}

/// income / (income + expense) * 100, dibulatkan.
/// 0 jika keduanya 0.
int inflowPercent(int income, int expense) {
  final total = income + expense;
  if (total == 0) return 0;
  return (income / total * 100).round();
}

/// 100 - inflowPercent, kecuali keduanya 0 (hasil 0).
int outflowPercent(int income, int expense) {
  final total = income + expense;
  if (total == 0) return 0;
  return 100 - inflowPercent(income, expense);
}

/// Total pemasukan dan pengeluaran dalam satu minggu.
class WeekTotals {
  final int income;
  final int expense;
  const WeekTotals({required this.income, required this.expense});
}

/// 4 minggu dalam [year]/[month]: 1-7, 8-14, 15-21, 22-akhir bulan.
/// Hanya tipe income dan expense (transfer diabaikan). Transaksi di luar
/// year/month diabaikan. Menggunakan tanggal lokal (t.date.day).
List<WeekTotals> weeklyTotals(List<CuanTransaction> txs, int year, int month) {
  final result = <WeekTotals>[];
  for (var minggu = 0; minggu < 4; minggu++) {
    final dayStart = minggu * 7 + 1;
    final dayEnd =
        minggu == 3 ? DateTime(year, month + 1, 0).day : (minggu + 1) * 7;
    var income = 0;
    var expense = 0;
    for (final t in txs) {
      if (t.date.year != year || t.date.month != month) continue;
      if (t.isTransfer) continue;
      final day = t.date.day;
      if (day < dayStart || day > dayEnd) continue;
      if (t.type == TxType.income) {
        income += t.amount;
      } else if (t.type == TxType.expense) {
        expense += t.amount;
      }
    }
    result.add(WeekTotals(income: income, expense: expense));
  }
  return result;
}

/// Rata-rata pemasukan per minggu = total income / 4, dibulatkan.
int averageWeeklyIncome(List<WeekTotals> weeks) {
  final total = weeks.fold<int>(0, (sum, w) => sum + w.income);
  return (total / 4).round();
}
