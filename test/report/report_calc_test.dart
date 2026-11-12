import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/models.dart';
import 'package:cuanlist/report/report_calc.dart';

CuanTransaction tx({
  required String id,
  required String type,
  required int amount,
  required DateTime date,
  String? categoryId,
  String? categoryName,
  String? direction,
}) {
  return CuanTransaction(
    id: id,
    walletId: 'w1',
    type: type,
    amount: amount,
    date: date,
    createdBy: 'u1',
    categoryId: categoryId,
    categoryName: categoryName,
    direction: direction,
  );
}

void main() {
  group('calculateReport', () {
    test('menjumlahkan income dan expense', () {
      final report = calculateReport([
        tx(
          id: '1',
          type: TxType.income,
          amount: 5000000,
          date: DateTime(2026, 11, 1),
          categoryName: 'Gaji',
        ),
        tx(
          id: '2',
          type: TxType.expense,
          amount: 200000,
          date: DateTime(2026, 11, 2),
          categoryName: 'Makan',
        ),
        tx(
          id: '3',
          type: TxType.expense,
          amount: 300000,
          date: DateTime(2026, 11, 3),
          categoryName: 'Makan',
        ),
      ]);

      expect(report.income, 5000000);
      expect(report.expense, 500000);
      expect(report.net, 4500000);
      expect(report.expenseByCategory, {'Makan': 500000});
    });

    test('filter satu categoryId', () {
      final report = calculateReport(
        [
          tx(
            id: '1',
            type: TxType.expense,
            amount: 10000,
            date: DateTime(2026, 11, 1),
            categoryId: 'c1',
            categoryName: 'Makan',
          ),
          tx(
            id: '2',
            type: TxType.expense,
            amount: 20000,
            date: DateTime(2026, 11, 2),
            categoryId: 'c2',
            categoryName: 'Transport',
          ),
        ],
        categoryIds: {'c1'},
      );

      expect(report.expense, 10000);
      expect(report.expenseByCategory, {'Makan': 10000});
      expect(report.transactions.map((t) => t.id), ['1']);
    });

    test('filter beberapa categoryIds', () {
      final report = calculateReport(
        [
          tx(
            id: '1',
            type: TxType.expense,
            amount: 10000,
            date: DateTime(2026, 11, 1),
            categoryId: 'c1',
            categoryName: 'Makan',
          ),
          tx(
            id: '2',
            type: TxType.expense,
            amount: 20000,
            date: DateTime(2026, 11, 2),
            categoryId: 'c2',
            categoryName: 'Transport',
          ),
          tx(
            id: '3',
            type: TxType.expense,
            amount: 30000,
            date: DateTime(2026, 11, 3),
            categoryId: 'c3',
            categoryName: 'Belanja',
          ),
        ],
        categoryIds: {'c1', 'c3'},
      );

      expect(report.expense, 40000);
      expect(report.expenseByCategory, {'Makan': 10000, 'Belanja': 30000});
      expect(
        report.transactions.map((t) => t.id).toSet(),
        {'1', '3'},
      );
    });

    test('categoryIds kosong -> semua kategori', () {
      final report = calculateReport(
        [
          tx(
            id: '1',
            type: TxType.expense,
            amount: 10000,
            date: DateTime(2026, 11, 1),
            categoryId: 'c1',
            categoryName: 'Makan',
          ),
          tx(
            id: '2',
            type: TxType.expense,
            amount: 20000,
            date: DateTime(2026, 11, 2),
            categoryId: 'c2',
            categoryName: 'Transport',
          ),
        ],
        categoryIds: <String>{},
      );

      expect(report.expense, 30000);
      expect(report.expenseByCategory.length, 2);
    });

    test('transfer diabaikan', () {
      final report = calculateReport([
        tx(
          id: '1',
          type: TxType.income,
          amount: 1000000,
          date: DateTime(2026, 11, 1),
          categoryName: 'Gaji',
        ),
        tx(
          id: '2',
          type: TxType.transfer,
          amount: 400000,
          date: DateTime(2026, 11, 2),
          direction: 'out',
        ),
        tx(
          id: '3',
          type: TxType.transfer,
          amount: 400000,
          date: DateTime(2026, 11, 2),
          direction: 'in',
        ),
      ]);

      expect(report.income, 1000000);
      expect(report.expense, 0);
      expect(report.transactions.map((t) => t.id), ['1']);
      expect(report.expenseByCategory, isEmpty);
    });

    test('kategori null/kosong menjadi Tanpa kategori', () {
      final report = calculateReport([
        tx(
          id: '1',
          type: TxType.expense,
          amount: 10000,
          date: DateTime(2026, 11, 1),
        ),
        tx(
          id: '2',
          type: TxType.expense,
          amount: 20000,
          date: DateTime(2026, 11, 2),
          categoryName: '',
        ),
        tx(
          id: '3',
          type: TxType.expense,
          amount: 30000,
          date: DateTime(2026, 11, 3),
          categoryName: '   ',
        ),
      ]);

      expect(report.expenseByCategory, {'Tanpa kategori': 60000});
    });

    test('netByDay menjumlahkan signedAmount per hari', () {
      final report = calculateReport([
        tx(
          id: '1',
          type: TxType.income,
          amount: 300000,
          date: DateTime(2026, 11, 1, 8),
        ),
        tx(
          id: '2',
          type: TxType.expense,
          amount: 100000,
          date: DateTime(2026, 11, 1, 20),
        ),
        tx(
          id: '3',
          type: TxType.expense,
          amount: 50000,
          date: DateTime(2026, 11, 2, 9),
        ),
      ]);

      expect(report.netByDay, {
        DateTime(2026, 11, 1): 200000,
        DateTime(2026, 11, 2): -50000,
      });
    });

    test('transactions urut terbaru dulu', () {
      final report = calculateReport([
        tx(
          id: 'lama',
          type: TxType.income,
          amount: 1000,
          date: DateTime(2026, 11, 1),
        ),
        tx(
          id: 'baru',
          type: TxType.income,
          amount: 1000,
          date: DateTime(2026, 11, 9),
        ),
        tx(
          id: 'tengah',
          type: TxType.income,
          amount: 1000,
          date: DateTime(2026, 11, 5),
        ),
      ]);

      expect(report.transactions.map((t) => t.id), ['baru', 'tengah', 'lama']);
    });

    test('daftar kosong menghasilkan laporan nol', () {
      final report = calculateReport([]);

      expect(report.income, 0);
      expect(report.expense, 0);
      expect(report.net, 0);
      expect(report.expenseByCategory, isEmpty);
      expect(report.netByDay, isEmpty);
      expect(report.transactions, isEmpty);
    });
  });
}
