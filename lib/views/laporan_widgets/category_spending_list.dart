import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';
import 'category_breakdown.dart';
import 'currency_formatter.dart';

/// Daftar pengeluaran berdasarkan kategori dalam kartu.
class CategorySpendingList extends StatelessWidget {
  const CategorySpendingList({
    super.key,
    required this.rows,
    required this.categoryCount,
    this.iconFor,
  });

  final List<CategoryRow> rows;
  final int categoryCount;
  final IconData? Function(String namaKategori)? iconFor;

  @override
  Widget build(BuildContext context) {
    final totalExpense = rows.fold<int>(0, (sum, r) => sum + r.amount);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorsPalet.cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorsPalet.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul + jumlah kategori
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Pengeluaran Berdasarkan Kategori',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: ColorsPalet.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$categoryCount Kategori',
                      style: TextStyle(
                        fontSize: 12,
                        color: ColorsPalet.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (rows.isEmpty)
            Text(
              'Belum ada pengeluaran bulan ini.',
              style: TextStyle(fontSize: 13, color: ColorsPalet.textSecondary),
            )
          else
            Column(
              children: List.generate(rows.length, (i) {
                final row = rows[i];
                final warna = colorForIndex(i);
                final pct = totalExpense == 0 ? 0.0 : row.amount / totalExpense;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nama + nominal + ikon
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: warna.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              row.isOther
                                  ? Icons.more_horiz
                                  : (iconFor?.call(row.name) ??
                                        iconForCategory(row.name)),
                              color: warna,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  row.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: ColorsPalet.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Proporsi ${row.percent}%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: ColorsPalet.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                formatRupiah(row.amount),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: ColorsPalet.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${row.count} transaksi',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: ColorsPalet.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Bilah progres tinggi 6 dp, radius penuh.
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: SizedBox.fromSize(
                          size: Size.fromHeight(6),
                          child: LinearProgressIndicator(
                            minHeight: 6,
                            value: pct.clamp(0.0, 1.0),
                            backgroundColor: warna.withValues(alpha: 0.15),
                            valueColor: AlwaysStoppedAnimation<Color>(warna),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}
