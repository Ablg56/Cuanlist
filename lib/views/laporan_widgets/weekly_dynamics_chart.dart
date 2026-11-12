import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';
import 'currency_formatter.dart';
import 'report_math.dart';

/// Grafik batang dinamika mingguan (4 kolom). Tanpa paket grafik.
class WeeklyDynamicsChart extends StatelessWidget {
  const WeeklyDynamicsChart({
    super.key,
    required this.weeks,
    this.currentWeekIndex,
  });

  final List<WeekTotals> weeks;
  final int? currentWeekIndex;

  /// Tinggi total area batang (label nominal + batang).
  static const double _chartHeight = 150.0;
  /// Tinggi tetap label nominal di atas batang.
  static const double _numberLabelHeight = 18.0;
  /// Jarak antara label nominal dan area batang.
  static const double _barAreaSpacing = 8.0;
  /// Tinggi area batang (dikurangi label dan jarak dari [_chartHeight]).
  static const double _barAreaHeight = 124.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // constraints dipakai untuk mengetahui lebar tersedia pada kolom.
        final columnWidth = (constraints.maxWidth / 4).clamp(40.0, 200.0);

        int maxValue = 0;
        for (final w in weeks) {
          maxValue = math.max(maxValue, w.income);
          maxValue = math.max(maxValue, w.expense);
        }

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
            mainAxisSize: MainAxisSize.min,
            children: [
              // Judul + legenda. Saat teks diperbesar, legenda turun ke baris
              // berikutnya agar tidak menghimpit judul (mencegah overflow).
              if (MediaQuery.textScalerOf(context).scale(1) > 1.2)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _judulDinamika(),
                    const SizedBox(height: 8),
                    _legendaRow(),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: _judulDinamika()),
                    _legendaRow(),
                  ],
                ),
              const SizedBox(height: 20),

              // Area batang (tinggi tetap)
              SizedBox(
                height: _chartHeight,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Label nominal di atas tiap kolom (tinggi tetap, teks
                    // mengecil dengan FittedBox agar tidak meluap).
                    Row(
                      children: List.generate(4, (i) {
                        return Expanded(
                          child: SizedBox(
                            width: columnWidth,
                            height: _numberLabelHeight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.center,
                              child: Text(
                                weeks[i].income == 0
                                    ? '0'
                                    : formatSingkat(
                                        weeks[i].income,
                                        tanda: true,
                                      ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: ColorsPalet.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: _barAreaSpacing),
                    // Batang dengan tinggi tetap (_barAreaHeight), tidak ada
                    // Expanded vertikal sehingga area tidak bisa melebihi
                    // [_chartHeight].
                    SizedBox(
                      height: _barAreaHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(4, (i) {
                          return Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    _bar(
                                      weeks[i].income,
                                      maxValue,
                                      _barAreaHeight,
                                      ColorsPalet.inflowGreen,
                                      key: ValueKey('bar-in-$i'),
                                    ),
                                    const SizedBox(width: 6),
                                    _bar(
                                      weeks[i].expense,
                                      maxValue,
                                      _barAreaHeight,
                                      ColorsPalet.outflowRed,
                                      key: ValueKey('bar-out-$i'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),

              // Garis dasar tipis tepat di bawah batang (tanpa celah).
              Row(
                children: List.generate(
                  4,
                  (i) => Expanded(
                    child: Center(
                      child: Container(
                        key: ValueKey('baseline-$i'),
                        width: 38,
                        height: 1,
                        color: ColorsPalet.border,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Label Mgg N (aman dari overflow horizontal).
              Row(
                children: List.generate(4, (i) {
                  return Expanded(
                    child: SizedBox(
                      width: columnWidth,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Mgg ${i + 1}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: currentWeekIndex == i
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: currentWeekIndex == i
                                ? ColorsPalet.textPrimary
                                : ColorsPalet.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              Divider(color: ColorsPalet.border, height: 1),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      'Rata-rata mingguan: ',
                      style: TextStyle(
                        fontSize: 13,
                        color: ColorsPalet.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      formatRupiah(averageWeeklyIncome(weeks)),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: ColorsPalet.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _judulDinamika() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Dinamika Mingguan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: ColorsPalet.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Perbandingan arus kas masuk & keluar',
          style: TextStyle(
            fontSize: 12,
            color: ColorsPalet.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _legendaRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _legenda(ColorsPalet.inflowGreen, 'Masuk'),
        const SizedBox(width: 12),
        _legenda(ColorsPalet.outflowRed, 'Keluar'),
      ],
    );
  }

  Container _legenda(Color warna, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }

  /// Tinggi batang proporsional terhadap nilai terbesar semua minggu.
  /// Maksimum [_barAreaHeight]; nilai > 0 minimal 4 dp; nilai 0 tanpa batang.
  Widget _bar(
    int value,
    int maxValue,
    double maxHeight,
    Color warna, {
    Key? key,
  }) {
    final height = maxValue == 0 || value == 0
        ? 0.0
        : (value / maxValue * maxHeight).clamp(4.0, maxHeight);
    return SizedBox(
      key: key,
      width: 16,
      height: height,
      child: height == 0
          ? null
          : Container(
              decoration: BoxDecoration(
                color: warna,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ),
    );
  }
}
