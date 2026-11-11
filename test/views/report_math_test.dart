import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/models.dart';
import 'package:cuanlist/views/laporan_widgets/report_math.dart';

void main() {
  group('surplusPercent', () {
    test('data desain: surplus 61%', () {
      expect(surplusPercent(18500000, 7230000), 61);
    });

    test('defisit menghasilkan negatif', () {
      expect(surplusPercent(3000000, 5000000), -67);
    });

    test('income 0 -> 0', () {
      expect(surplusPercent(0, 5000000), 0);
      expect(surplusPercent(0, 0), 0);
    });
  });

  group('inflowPercent', () {
    test('data desain: inflow 72%', () {
      expect(inflowPercent(18500000, 7230000), 72);
    });

    test('pembulatan biasa', () {
      expect(inflowPercent(3000000, 5000000), 38); // 37.5 -> 38
    });

    test('keduanya 0 -> 0', () {
      expect(inflowPercent(0, 0), 0);
    });

    test('income 0 tetapi expense ada -> 0', () {
      expect(inflowPercent(0, 5000000), 0);
    });
  });

  group('outflowPercent', () {
    test('data desain: outflow 28%', () {
      expect(outflowPercent(18500000, 7230000), 28);
    });

    test('100 - inflow', () {
      expect(outflowPercent(3000000, 5000000), 62); // 100 - 38
    });

    test('keduanya 0 -> 0', () {
      expect(outflowPercent(0, 0), 0);
    });

    test('hanya expense -> outflow 100%', () {
      expect(outflowPercent(0, 5000000), 100);
    });
  });

  group('weeklyTotals', () {
    CuanTransaction tx({
      required int year,
      required int month,
      required int day,
      required String type,
      required int amount,
      bool transfer = false,
    }) {
      return CuanTransaction(
        id: 'tx_${type}_$day',
        walletId: 'w1',
        type: type,
        amount: amount,
        date: DateTime(year, month, day),
        createdBy: 'test',
        direction: transfer ? 'out' : null,
        transferId: transfer ? 't' : null,
      );
    }

    test('data desain: pemasukan per minggu dan total pengeluaran', () {
      final txs = <CuanTransaction>[
        tx(year: 2026, month: 10, day: 3, type: TxType.income, amount: 1000000),
        tx(year: 2026, month: 10, day: 5, type: TxType.income, amount: 3200000), // minggu 1 = 4.2 jt
        tx(year: 2026, month: 10, day: 10, type: TxType.income, amount: 5100000), // minggu 2
        tx(year: 2026, month: 10, day: 18, type: TxType.income, amount: 3800000), // minggu 3
        tx(year: 2026, month: 10, day: 25, type: TxType.income, amount: 5400000), // minggu 4
        tx(year: 2026, month: 10, day: 4, type: TxType.expense, amount: 700000),
        tx(year: 2026, month: 10, day: 9, type: TxType.expense, amount: 1300000),
        tx(year: 2026, month: 10, day: 16, type: TxType.expense, amount: 3000000),
        tx(year: 2026, month: 10, day: 23, type: TxType.expense, amount: 2230000),
      ];

      final weeks = weeklyTotals(txs, 2026, 10);
      expect(weeks.length, 4);
      expect(weeks[0].income, 4200000);
      expect(weeks[1].income, 5100000);
      expect(weeks[2].income, 3800000);
      expect(weeks[3].income, 5400000);
      expect(weeks[0].expense, 700000);
      expect(weeks[1].expense, 1300000);
      expect(weeks[2].expense, 3000000);
      expect(weeks[3].expense, 2230000);
      expect(averageWeeklyIncome(weeks), 4625000);
    });

    test('batas tanggal: hari 7 minggu 1, 8 minggu 2, 21 minggu 3, 22 dan 31 minggu 4', () {
      final txs = <CuanTransaction>[
        tx(year: 2026, month: 10, day: 7, type: TxType.income, amount: 1000),
        tx(year: 2026, month: 10, day: 8, type: TxType.income, amount: 2000),
        tx(year: 2026, month: 10, day: 21, type: TxType.income, amount: 3000),
        tx(year: 2026, month: 10, day: 22, type: TxType.income, amount: 4000),
        tx(year: 2026, month: 10, day: 31, type: TxType.income, amount: 5000),
      ];
      final weeks = weeklyTotals(txs, 2026, 10);
      expect(weeks[0].income, 1000);
      expect(weeks[1].income, 2000);
      expect(weeks[2].income, 3000);
      expect(weeks[3].income, 9000); // 4000 + 5000
    });

    test('Februari 28 (non-kabisat): minggu 4 hingga hari 28', () {
      final txs = <CuanTransaction>[
        tx(year: 2026, month: 2, day: 22, type: TxType.income, amount: 1000),
        tx(year: 2026, month: 2, day: 28, type: TxType.income, amount: 2000),
      ];
      final weeks = weeklyTotals(txs, 2026, 2);
      expect(weeks[3].income, 3000);
    });

    test('Februari 29 (kabisat): minggu 4 hingga hari 29', () {
      final txs = <CuanTransaction>[
        tx(year: 2024, month: 2, day: 29, type: TxType.income, amount: 1000),
      ];
      final weeks = weeklyTotals(txs, 2024, 2);
      expect(weeks[3].income, 1000);
    });

    test('transfer tidak dihitung', () {
      final txs = <CuanTransaction>[
        tx(year: 2026, month: 10, day: 5, type: TxType.transfer, amount: 999999, transfer: true),
        tx(year: 2026, month: 10, day: 5, type: TxType.income, amount: 1000),
      ];
      final weeks = weeklyTotals(txs, 2026, 10);
      expect(weeks[0].income, 1000);
      expect(weeks[0].expense, 0);
    });

    test('transaksi di luar year/month diabaikan', () {
      final txs = <CuanTransaction>[
        tx(year: 2026, month: 10, day: 5, type: TxType.income, amount: 1000),
        CuanTransaction(
          id: 'tx_out_month',
          walletId: 'w1',
          type: TxType.income,
          amount: 5000,
          date: DateTime(2026, 11, 5),
          createdBy: 'test',
        ),
      ];
      final weeks = weeklyTotals(txs, 2026, 10);
      expect(weeks[0].income, 1000);
    });

    test('daftar kosong menghasilkan 4 minggu bernilai nol', () {
      final weeks = weeklyTotals(<CuanTransaction>[], 2026, 10);
      expect(weeks.length, 4);
      for (final w in weeks) {
        expect(w.income, 0);
        expect(w.expense, 0);
      }
      expect(averageWeeklyIncome(weeks), 0);
    });
  });
}
