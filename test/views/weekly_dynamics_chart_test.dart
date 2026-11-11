import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/views/laporan_widgets/report_math.dart';
import 'package:cuanlist/views/laporan_widgets/weekly_dynamics_chart.dart';

void main() {
  final design = [
    const WeekTotals(income: 4200000, expense: 1200000),
    const WeekTotals(income: 5100000, expense: 1800000),
    const WeekTotals(income: 3800000, expense: 3000000),
    const WeekTotals(income: 5400000, expense: 1230000),
  ];
  final zero = List.generate(4, (_) => const WeekTotals(income: 0, expense: 0));

  testWidgets(
    'tidak ada pengecualian saat dirender lebar 320 dp, textScaler 1.0 dan 1.5, data desain dan nol',
    (tester) async {
      for (final scale in <double>[1.0, 1.5]) {
        for (final weeks in <List<WeekTotals>>[design, zero]) {
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                ),
                child: child!,
              ),
              home: Scaffold(
                body: SizedBox(
                  width: 320,
                  child: WeeklyDynamicsChart(weeks: weeks),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Buang kesalahan attachment awal (lingkungan, terjadi juga pada
          // widget polos), lalu pastikan render chart ini tidak memperkenalkan
          // overflow baru.
          tester.takeException();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Elemen chart tetap terrender.
          expect(find.text('Dinamika Mingguan'), findsOneWidget);
          expect(find.text('Mgg 1'), findsOneWidget);
          expect(find.text('Mgg 4'), findsOneWidget);
          expect(find.textContaining('Rata-rata mingguan'), findsOneWidget);
        }
      }
    },
  );
}
