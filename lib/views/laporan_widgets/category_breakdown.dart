import 'package:flutter/material.dart';

import '../../models.dart';
import '../../palete/color_palet.dart';
import '../../utils/transaksi_helper.dart';

/// Satu baris dalam daftar pengeluaran berdasarkan kategori.
class CategoryRow {
  const CategoryRow({
    required this.name,
    required this.amount,
    required this.count,
    required this.percent,
    required this.isOther,
  });

  final String name;
  final int amount;
  final int count;
  final int percent;
  final bool isOther;
}

/// Jumlah kategori sebenarnya (sebelum pengelompokan "Lainnya").
int categoryCount(Map<String, int> expenseByCategory) {
  return expenseByCategory.length;
}

/// Urut dari nominal terbesar (seri: urut nama).
/// count = jumlah transaksi expense (bukan transfer) dengan categoryName yang
/// sama; transaksi tanpa categoryName memakai kunci "Tanpa kategori".
/// percent = round(amount*100/totalExpense), 0 jika total 0.
/// Jika kategori <= 5, kembalikan semuanya.
/// Jika > 5, kembalikan 4 teratas ditambah satu baris "Lainnya" (isOther true)
/// berisi jumlah amount dan count sisanya.
List<CategoryRow> buildCategoryRows(
  Map<String, int> expenseByCategory,
  List<CuanTransaction> txs,
) {
  final totalExpense =
      expenseByCategory.values.fold<int>(0, (sum, v) => sum + v);

  // Hitung count per categoryName dari transaksi expense (bukan transfer).
  final countByName = <String, int>{};
  for (final t in txs) {
    if (t.isTransfer) continue;
    if (t.type != TxType.expense) continue;
    final name = t.categoryName ?? 'Tanpa kategori';
    countByName[name] = (countByName[name] ?? 0) + 1;
  }

  final entries = expenseByCategory.entries.toList()
    ..sort((a, b) {
      final c = b.value.compareTo(a.value); // nominal terbesar dulu
      if (c != 0) return c;
      return a.key.compareTo(b.key); // seri: urut nama
    });

  final result = <CategoryRow>[];
  if (entries.length <= 5) {
    for (final e in entries) {
      result.add(CategoryRow(
        name: e.key,
        amount: e.value,
        count: countByName[e.key] ?? 0,
        percent: totalExpense == 0 ? 0 : (e.value * 100 / totalExpense).round(),
        isOther: false,
      ));
    }
    return result;
  }

  // > 5 kategori: 4 teratas + satu baris "Lainnya".
  final top4 = entries.take(4).toList();
  int restAmount = 0;
  int restCount = 0;
  for (final e in entries.skip(4)) {
    restAmount += e.value;
    restCount += countByName[e.key] ?? 0;
  }
  for (final e in top4) {
    result.add(CategoryRow(
      name: e.key,
      amount: e.value,
      count: countByName[e.key] ?? 0,
      percent: totalExpense == 0 ? 0 : (e.value * 100 / totalExpense).round(),
      isOther: false,
    ));
  }
  result.add(CategoryRow(
    name: 'Lainnya',
    amount: restAmount,
    count: restCount,
    percent: totalExpense == 0 ? 0 : (restAmount * 100 / totalExpense).round(),
    isOther: true,
  ));
  return result;
}

/// Ikon untuk [name] (pencocokan tidak peka huruf besar/kecil).
/// Delegasi langsung ke [TransactionHelper.getIcon] yang juga dipakai
/// history_transaksi.dart, sehingga ikon laporan selalu sama dengan ikon history.
/// Baris "Lainnya" sebaiknya memakai Icons.more_horiz (ditangani di widget).
///
/// Disalin dari history_transaksi.dart (samakan jika berubah).
IconData iconForCategory(String name) {
  return TransactionHelper.getIcon(name);
}

/// Warna baris menurut urutan [i] (0-3 = category1..4, lainnya = category5).
Color colorForIndex(int i) {
  switch (i) {
    case 0:
      return ColorsPalet.category1;
    case 1:
      return ColorsPalet.category2;
    case 2:
      return ColorsPalet.category3;
    case 3:
      return ColorsPalet.category4;
    default:
      return ColorsPalet.category5;
  }
}
