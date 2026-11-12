import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/views/laporan_widgets/report_math.dart';
import 'package:cuanlist/views/laporan_widgets/weekly_dynamics_chart.dart';

const List<WeekTotals> _design = [
  WeekTotals(income: 4200000, expense: 1200000),
  WeekTotals(income: 5100000, expense: 1800000),
  WeekTotals(income: 3800000, expense: 3000000),
  WeekTotals(income: 5400000, expense: 1230000),
];

const List<WeekTotals> _onlyIncome = [
  WeekTotals(income: 4200000, expense: 0),
  WeekTotals(income: 5100000, expense: 0),
  WeekTotals(income: 3800000, expense: 0),
  WeekTotals(income: 5400000, expense: 0),
];

const List<WeekTotals> _onlyExpense = [
  WeekTotals(income: 0, expense: 1200000),
  WeekTotals(income: 0, expense: 1800000),
  WeekTotals(income: 0, expense: 3000000),
  WeekTotals(income: 0, expense: 1230000),
];

const List<WeekTotals> _zero = [
  WeekTotals(income: 0, expense: 0),
  WeekTotals(income: 0, expense: 0),
  WeekTotals(income: 0, expense: 0),
  WeekTotals(income: 0, expense: 0),
];

Future<void> _pumpChart(
  WidgetTester tester,
  List<WeekTotals> weeks, {
  double textScale = 1.0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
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
}

Rect _rect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(ValueKey(key)));

/// Semua batang yang bernilai > 0 harus berdiri tepat di garis dasar.
/// Batang bernilai 0 tidak boleh punya tinggi.
void _expectBarsOnBaseline(WidgetTester tester, List<WeekTotals> weeks) {
  for (var i = 0; i < weeks.length; i++) {
    final baseline = _rect(tester, 'baseline-$i');
    final inBar = _rect(tester, 'bar-in-$i');
    final outBar = _rect(tester, 'bar-out-$i');

    if (weeks[i].income > 0) {
      expect(
        tester.getBottomLeft(find.byKey(ValueKey('bar-in-$i'))).dy,
        moreOrLessEquals(baseline.top, epsilon: 0.01),
        reason: 'batang masuk minggu ${i + 1} harus menempel di garis dasar',
      );
    } else {
      expect(inBar.height, 0, reason: 'batang masuk minggu ${i + 1} kosong');
    }

    if (weeks[i].expense > 0) {
      expect(
        tester.getBottomLeft(find.byKey(ValueKey('bar-out-$i'))).dy,
        moreOrLessEquals(baseline.top, epsilon: 0.01),
        reason: 'batang keluar minggu ${i + 1} harus menempel di garis dasar',
      );
    } else {
      expect(outBar.height, 0, reason: 'batang keluar minggu ${i + 1} kosong');
    }

    if (weeks[i].income > 0 && weeks[i].expense > 0) {
      expect(
        inBar.bottom,
        moreOrLessEquals(outBar.bottom, epsilon: 0.01),
        reason: 'dasar batang masuk & keluar minggu ${i + 1} harus sama',
      );
    }
  }
}

void main() {
  testWidgets('data desain: kedua batang berdiri di garis dasar yang sama', (
    tester,
  ) async {
    await _pumpChart(tester, _design);
    expect(tester.takeException(), isNull);
    _expectBarsOnBaseline(tester, _design);

    expect(find.text('Mgg 1'), findsOneWidget);
    expect(find.text('Mgg 4'), findsOneWidget);
  });

  testWidgets('data hanya-masuk: batang masuk menempel di garis dasar', (
    tester,
  ) async {
    await _pumpChart(tester, _onlyIncome);
    expect(tester.takeException(), isNull);
    _expectBarsOnBaseline(tester, _onlyIncome);
  });

  testWidgets('data hanya-keluar: batang keluar menempel di garis dasar', (
    tester,
  ) async {
    await _pumpChart(tester, _onlyExpense);
    expect(tester.takeException(), isNull);
    _expectBarsOnBaseline(tester, _onlyExpense);
  });

  testWidgets('data nol: tidak ada batang yang tampil', (tester) async {
    await _pumpChart(tester, _zero);
    expect(tester.takeException(), isNull);
    _expectBarsOnBaseline(tester, _zero);

    for (var i = 0; i < _zero.length; i++) {
      expect(_rect(tester, 'bar-in-$i').height, 0);
      expect(_rect(tester, 'bar-out-$i').height, 0);
    }
  });

  testWidgets('tanpa overflow pada lebar 320 dp, textScaler 1.0 dan 1.5', (
    tester,
  ) async {
    for (final scale in <double>[1.0, 1.5]) {
      for (final weeks in <List<WeekTotals>>[
        _design,
        _onlyIncome,
        _onlyExpense,
        _zero,
      ]) {
        await _pumpChart(tester, weeks, textScale: scale);
        final error = tester.takeException();
        expect(
          error,
          isNull,
          reason: 'overflow pada textScaler $scale',
        );
        expect(find.text('Dinamika Mingguan'), findsOneWidget);
        expect(find.textContaining('Rata-rata mingguan'), findsOneWidget);
      }
    }
  });
}
