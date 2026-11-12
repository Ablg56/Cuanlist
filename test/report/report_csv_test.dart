import 'dart:convert';

import 'package:cuanlist/models.dart';
import 'package:cuanlist/report/csv_saver.dart';
import 'package:cuanlist/report/report_csv.dart';
import 'package:flutter_test/flutter_test.dart';

CuanTransaction _tx({
  String id = 't1',
  String walletId = 'w1',
  String type = TxType.expense,
  int amount = 1000,
  DateTime? date,
  String? categoryName,
  String note = '',
}) {
  return CuanTransaction(
    id: id,
    walletId: walletId,
    type: type,
    amount: amount,
    categoryName: categoryName,
    date: date ?? DateTime(2026, 3, 7),
    note: note,
    createdBy: 'u1',
  );
}

void main() {
  group('buildReportCsv', () {
    test('header kolom benar', () {
      final csv = buildReportCsv(const [], const {});
      final baris = csv.split('\r\n');
      expect(baris.first, 'Tanggal;Dompet;Jenis;Kategori;Nominal;Keterangan');
      expect(baris[1], '');
    });

    test('daftar kosong hanya berisi header tanpa BOM di string', () {
      expect(
        buildReportCsv(const [], const {}),
        'Tanggal;Dompet;Jenis;Kategori;Nominal;Keterangan\r\n',
      );
    });

    test('pengeluaran bertanda minus, pemasukan positif', () {
      final csv = buildReportCsv([
        _tx(id: 'a', type: TxType.income, amount: 5000),
        _tx(id: 'b', type: TxType.expense, amount: 15000),
      ], const {'w1': 'Dompet Utama'});
      final rows = csv.split('\r\n');
      expect(rows[1], '2026-03-07;Dompet Utama;Pemasukan;;5000;');
      expect(rows[2], '2026-03-07;Dompet Utama;Pengeluaran;;-15000;');
    });

    test('id dompet tak dikenal dipakai sebagai nama', () {
      final csv = buildReportCsv([_tx(walletId: 'w-x')], const {});
      expect(csv, contains(';w-x;'));
    });

    test('meng-escape pemisah titik koma', () {
      final csv = buildReportCsv([_tx(note: 'makan; minum')], const {});
      expect(csv, contains(';"makan; minum"'));
    });

    test('meng-escape tanda kutip ganda', () {
      final csv = buildReportCsv([_tx(note: 'kata "halo"')], const {});
      expect(csv, contains(';"kata ""halo"""'));
    });

    test('meng-escape baris baru', () {
      final csv = buildReportCsv([_tx(note: 'baris1\nbaris2')], const {});
      expect(csv, contains(';"baris1\nbaris2"'));
    });

    test('meng-escape koma', () {
      final csv = buildReportCsv([_tx(note: 'a,b')], const {});
      expect(csv, contains(';"a,b"'));
    });

    test('urutan dari terlama ke terbaru', () {
      final csv = buildReportCsv([
        _tx(id: 'baru', date: DateTime(2026, 3, 20), amount: 2),
        _tx(id: 'lama', date: DateTime(2026, 3, 1), amount: 1),
      ], const {});
      final rows = csv.split('\r\n');
      expect(rows[1], startsWith('2026-03-01;'));
      expect(rows[2], startsWith('2026-03-20;'));
    });

    test('tanggal berformat yyyy-MM-dd', () {
      final csv = buildReportCsv([
        _tx(date: DateTime(2026, 1, 5)),
      ], const {});
      expect(csv, contains('2026-01-05;'));
    });
  });

  group('csvToBytes', () {
    final csv = buildReportCsv(const [], const {});

    test('tiga byte pertama adalah BOM UTF-8', () {
      final bytes = csvToBytes(csv);
      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
    });

    test('byte keempat adalah T (0x54), bukan 0xC3', () {
      final bytes = csvToBytes(csv);
      expect(bytes[3], 0x54); // 'T'
      expect(bytes[0], isNot(0xC3));
    });

    test('tanpa BOM, byte pertama adalah T', () {
      final bytes = csvToBytes(csv, bom: false);
      expect(bytes.first, 0x54);
      expect(bytes.sublist(0, 3), isNot([0xEF, 0xBB, 0xBF]));
    });

    test('huruf non-ASCII ter-encode UTF-8 dengan benar', () {
      final teks = buildReportCsv([
        _tx(note: 'kafé'),
      ], const {});
      final bytes = csvToBytes(teks);
      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      expect(bytes, containsAllInOrder([0xC3, 0xA9])); // é
      expect(utf8.decode(bytes.sublist(3)), contains('kafé'));
    });

    test('tidak ada BOM di tengah data', () {
      final teks = buildReportCsv([
        _tx(note: 'é;é'),
      ], const {});
      final bytes = csvToBytes(teks);
      var jumlah = 0;
      for (var i = 0; i + 2 < bytes.length; i++) {
        if (bytes[i] == 0xEF &&
            bytes[i + 1] == 0xBB &&
            bytes[i + 2] == 0xBF) {
          jumlah++;
        }
      }
      expect(jumlah, 1);
      expect(csvToBytes(teks, bom: false).contains(0xEF), isFalse);
    });
  });
}
