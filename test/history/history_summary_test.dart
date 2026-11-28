import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/models.dart';
import 'package:cuanlist/history/history_summary.dart';

HistCuanTransaction tx({
  required String id,
  required String walletId,
  required String type,
  required int amount,
  required DateTime date,
  String? direction,
  String? counterWalletId,
  String? transferId,
  String categoryName = '',
  String createdBy = 'u1',
  String? walletName,
}) {
  return HistCuanTransaction(
    id: id,
    walletId: walletId,
    time: '',
    type: type,
    amount: amount,
    date: date,
    createdBy: createdBy,
    categoryName: categoryName,
    direction: direction,
    counterWalletId: counterWalletId,
    transferId: transferId,
    walletName: walletName,
  );
}

void main() {
  group('semua dompet', () {
    test('transfer diabaikan, hanya income dan expense', () {
      final txs = [
        tx(
          id: 'i1',
          walletId: 'w1',
          type: TxType.income,
          amount: 5_000_000,
          date: DateTime(2026, 11, 10),
        ),
        tx(
          id: 'e1',
          walletId: 'w1',
          type: TxType.expense,
          amount: 550_000,
          date: DateTime(2026, 11, 11),
        ),
        tx(
          id: 't1',
          walletId: 'w1',
          type: TxType.transfer,
          amount: 1_500_000,
          date: DateTime(2026, 11, 12),
          direction: 'out',
          counterWalletId: 'w2',
        ),
        tx(
          id: 't2',
          walletId: 'w2',
          type: TxType.transfer,
          amount: 1_500_000,
          date: DateTime(2026, 11, 12),
          direction: 'in',
          counterWalletId: 'w1',
        ),
      ];

      final result = monthlyTotals(txs, selectedWalletId: null);

      expect(result.income, 5_000_000);
      expect(result.expense, 550_000);
      expect(result.net, 4_450_000);
    });

    test('daftar kosong nol semua', () {
      final result = monthlyTotals([], selectedWalletId: null);
      expect(result.income, 0);
      expect(result.expense, 0);
      expect(result.net, 0);
    });
  });

  group('satu dompet', () {
    const wallet = 'w1';

    test('transfer masuk dihitung sebagai pemasukan', () {
      final txs = [
        tx(
          id: 't1',
          walletId: wallet,
          type: TxType.transfer,
          amount: 1_500_000,
          date: DateTime(2026, 11, 10),
          direction: 'in',
          counterWalletId: 'w2',
        ),
      ];

      final result = monthlyTotals(txs, selectedWalletId: wallet);

      expect(result.income, 1_500_000);
      expect(result.expense, 0);
      expect(result.net, 1_500_000);
    });

    test('transfer keluar dihitung sebagai pengeluaran', () {
      final txs = [
        tx(
          id: 't1',
          walletId: wallet,
          type: TxType.transfer,
          amount: 1_000_000,
          date: DateTime(2026, 11, 10),
          direction: 'out',
          counterWalletId: 'w2',
        ),
      ];

      final result = monthlyTotals(txs, selectedWalletId: wallet);

      expect(result.income, 0);
      expect(result.expense, 1_000_000);
      expect(result.net, -1_000_000);
    });

    test('hanya transfer masuk 1,5 juta', () {
      final txs = [
        tx(
          id: 't1',
          walletId: wallet,
          type: TxType.transfer,
          amount: 1_500_000,
          date: DateTime(2026, 11, 10),
          direction: 'in',
          counterWalletId: 'w2',
        ),
      ];

      final result = monthlyTotals(txs, selectedWalletId: wallet);

      expect(result.income, 1_500_000);
      expect(result.expense, 0);
      expect(result.net, 1_500_000);
    });

    test('contoh Tunai: pemasukan 5 juta, pengeluaran 3,15 juta, surplus 1,85 juta', () {
      final txs = [
        tx(
          id: 'i1',
          walletId: wallet,
          type: TxType.income,
          amount: 5_000_000,
          date: DateTime(2026, 11, 5),
        ),
        tx(
          id: 'e1',
          walletId: wallet,
          type: TxType.expense,
          amount: 550_000,
          date: DateTime(2026, 11, 6),
        ),
        tx(
          id: 't1',
          walletId: wallet,
          type: TxType.transfer,
          amount: 100_000,
          date: DateTime(2026, 11, 7),
          direction: 'out',
          counterWalletId: 'w2',
        ),
        tx(
          id: 't2',
          walletId: wallet,
          type: TxType.transfer,
          amount: 1_500_000,
          date: DateTime(2026, 11, 8),
          direction: 'out',
          counterWalletId: 'w3',
        ),
        tx(
          id: 't3',
          walletId: wallet,
          type: TxType.transfer,
          amount: 1_000_000,
          date: DateTime(2026, 11, 9),
          direction: 'out',
          counterWalletId: 'w4',
        ),
      ];

      final result = monthlyTotals(txs, selectedWalletId: wallet);

      expect(result.income, 5_000_000);
      expect(result.expense, 550_000 + 100_000 + 1_500_000 + 1_000_000);
      expect(result.expense, 3_150_000);
      expect(result.net, 1_850_000);
    });

    test('transfer dompet lain diabaikan', () {
      final txs = [
        tx(
          id: 't1',
          walletId: 'w9',
          type: TxType.transfer,
          amount: 999_999,
          date: DateTime(2026, 11, 10),
          direction: 'in',
          counterWalletId: wallet,
        ),
      ];

      final result = monthlyTotals(txs, selectedWalletId: wallet);

      expect(result.income, 0);
      expect(result.expense, 0);
      expect(result.net, 0);
    });

    test('transfer tanpa arah diabaikan', () {
      final txs = [
        tx(
          id: 't1',
          walletId: wallet,
          type: TxType.transfer,
          amount: 500_000,
          date: DateTime(2026, 11, 10),
        ),
        tx(
          id: 't2',
          walletId: wallet,
          type: TxType.transfer,
          amount: 250_000,
          date: DateTime(2026, 11, 11),
          direction: null,
        ),
      ];

      final result = monthlyTotals(txs, selectedWalletId: wallet);

      expect(result.income, 0);
      expect(result.expense, 0);
      expect(result.net, 0);
    });

    test('daftar kosong nol semua', () {
      final result = monthlyTotals([], selectedWalletId: wallet);
      expect(result.income, 0);
      expect(result.expense, 0);
      expect(result.net, 0);
    });

    test('nominal besar tanpa pembulatan', () {
      final txs = [
        tx(
          id: 'i1',
          walletId: wallet,
          type: TxType.income,
          amount: 9_999_999_999,
          date: DateTime(2026, 11, 1),
        ),
        tx(
          id: 'e1',
          walletId: wallet,
          type: TxType.expense,
          amount: 1,
          date: DateTime(2026, 11, 2),
        ),
      ];

      final result = monthlyTotals(txs, selectedWalletId: wallet);

      expect(result.income, 9_999_999_999);
      expect(result.expense, 1);
      expect(result.net, 9_999_999_998);
    });
  });
}
