import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';
import 'currency_formatter.dart';
import 'report_math.dart';

/// Kartu Arus Kas Bersih dengan latar gelap, total masuk/keluar, dan bilah rasio.
class NetCashflowCard extends StatelessWidget {
  const NetCashflowCard({
    super.key,
    required this.income,
    required this.expense,
  });

  final int income;
  final int expense;

  @override
  Widget build(BuildContext context) {
    final surplus = income - expense;
    final surplusPct = surplusPercent(income, expense);
    final inflowPct = inflowPercent(income, expense);
    final outflowPct = outflowPercent(income, expense);
    final hasData = income > 0 || expense > 0;
    final isSurplus = surplus >= 0;
    final total = income + expense;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorsPalet.surfaceDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris atas: judul kecil + lencana surplus/defisit
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Arus Kas Bersih (Net Cashflow)',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ),
              if (hasData)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: (isSurplus
                            ? ColorsPalet.inflowLight
                            : ColorsPalet.outflowRed)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSurplus ? Icons.trending_up : Icons.trending_down,
                        size: 14,
                        color: isSurplus
                            ? ColorsPalet.inflowLight
                            : ColorsPalet.outflowRed,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${isSurplus ? 'Surplus' : 'Defisit'} $surplusPct%',
                        style: TextStyle(
                          color: isSurplus
                              ? ColorsPalet.inflowLight
                              : ColorsPalet.outflowRed,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),

          // Nilai besar
          Text(
            formatBersih(surplus),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),

          Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
          const SizedBox(height: 16),

          // Dua kolom: Total Masuk / Total Keluar
          Row(
            children: [
              Expanded(
                child: _infoKolom(
                  ColorsPalet.inflowLight,
                  'Total Masuk',
                  formatRupiah(income),
                ),
              ),
              Container(
                width: 1,
                height: 22,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              Expanded(
                child: _infoKolom(
                  ColorsPalet.outflowRed,
                  'Total Keluar',
                  formatRupiah(expense),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Bilah rasio tinggi 8 dp, radius penuh
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox.fromSize(
              size: Size.fromHeight(8),
              child: LinearProgressIndicator(
                minHeight: 8,
                value: total == 0 ? 0 : inflowPct / 100,
                backgroundColor: total == 0
                    ? Colors.white.withValues(alpha: 0.15)
                    : ColorsPalet.outflowRed,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(ColorsPalet.inflowLight),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Label rasio kiri-kanan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rasio Arus Kas Inflow $inflowPct%',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              Text(
                'Outflow $outflowPct%',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Column _infoKolom(Color dotColor, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
