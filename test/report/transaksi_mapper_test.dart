import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/models.dart';
import 'package:cuanlist/report/transaksi_mapper.dart';

void main() {
  final date = DateTime(2026, 11, 5, 10, 30);
  final stamp = Timestamp.fromDate(date);

  group('transaksiFromMap', () {
    test('ALUR MASUK -> income', () {
      final tx = transaksiFromMap('t1', {
        'WALLET_ID': 'w1',
        'ALUR': 'MASUK',
        'NOMINAL': 250000,
        'TANGGAL': stamp,
        'KATEGORI_ID': 'c1',
        'KATEGORI_NAMA': 'Gaji',
        'KETERANGAN': 'Gaji bulanan',
        'USER_ID': 'u1',
      });

      expect(tx, isNotNull);
      expect(tx!.id, 't1');
      expect(tx.walletId, 'w1');
      expect(tx.type, TxType.income);
      expect(tx.amount, 250000);
      expect(tx.categoryId, 'c1');
      expect(tx.categoryName, 'Gaji');
      expect(tx.date, date);
      expect(tx.note, 'Gaji bulanan');
      expect(tx.createdBy, 'u1');
    });

    test('ALUR KELUAR -> expense', () {
      final tx = transaksiFromMap('t2', {
        'WALLET_ID': 'w1',
        'ALUR': 'KELUAR',
        'NOMINAL': 15000,
        'TANGGAL': stamp,
      });

      expect(tx, isNotNull);
      expect(tx!.type, TxType.expense);
      expect(tx.amount, 15000);
    });

    test('ALUR tidak dikenal -> null', () {
      final tx = transaksiFromMap('t3', {
        'WALLET_ID': 'w1',
        'ALUR': 'TRANSFER',
        'NOMINAL': 10000,
        'TANGGAL': stamp,
      });

      expect(tx, isNull);
    });

    test('NOMINAL int dipakai apa adanya', () {
      final tx = transaksiFromMap('t4', {
        'WALLET_ID': 'w1',
        'ALUR': 'MASUK',
        'NOMINAL': 175000,
        'TANGGAL': stamp,
      });

      expect(tx?.amount, 175000);
    });

    test('NOMINAL double dibulatkan', () {
      final bawah = transaksiFromMap('t5', {
        'WALLET_ID': 'w1',
        'ALUR': 'MASUK',
        'NOMINAL': 1500.4,
        'TANGGAL': stamp,
      });
      final atas = transaksiFromMap('t6', {
        'WALLET_ID': 'w1',
        'ALUR': 'MASUK',
        'NOMINAL': 1500.6,
        'TANGGAL': stamp,
      });

      expect(bawah?.amount, 1500);
      expect(atas?.amount, 1501);
    });

    test('NOMINAL <= 0 -> null', () {
      final nol = transaksiFromMap('t7', {
        'WALLET_ID': 'w1',
        'ALUR': 'MASUK',
        'NOMINAL': 0,
        'TANGGAL': stamp,
      });
      final negatif = transaksiFromMap('t8', {
        'WALLET_ID': 'w1',
        'ALUR': 'KELUAR',
        'NOMINAL': -5000,
        'TANGGAL': stamp,
      });

      expect(nol, isNull);
      expect(negatif, isNull);
    });

    test('TANGGAL hilang -> null', () {
      final tx = transaksiFromMap('t9', {
        'WALLET_ID': 'w1',
        'ALUR': 'MASUK',
        'NOMINAL': 10000,
      });

      expect(tx, isNull);
    });

    test('TANGGAL bukan Timestamp -> null', () {
      final tx = transaksiFromMap('t10', {
        'WALLET_ID': 'w1',
        'ALUR': 'MASUK',
        'NOMINAL': 10000,
        'TANGGAL': '2026-11-05',
      });

      expect(tx, isNull);
    });

    test('WALLET_ID hilang atau kosong -> null', () {
      final hilang = transaksiFromMap('t11', {
        'ALUR': 'MASUK',
        'NOMINAL': 10000,
        'TANGGAL': stamp,
      });
      final kosong = transaksiFromMap('t12', {
        'WALLET_ID': '',
        'ALUR': 'MASUK',
        'NOMINAL': 10000,
        'TANGGAL': stamp,
      });

      expect(hilang, isNull);
      expect(kosong, isNull);
    });

    test('KETERANGAN hilang -> string kosong', () {
      final tx = transaksiFromMap('t13', {
        'WALLET_ID': 'w1',
        'ALUR': 'MASUK',
        'NOMINAL': 10000,
        'TANGGAL': stamp,
      });

      expect(tx?.note, '');
      expect(tx?.createdBy, '');
      expect(tx?.categoryId, isNull);
      expect(tx?.categoryName, isNull);
    });
  });
}
