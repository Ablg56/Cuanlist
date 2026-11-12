import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/views/laporan_widgets/currency_formatter.dart';

void main() {
  group('formatRupiah', () {
    test('nol -> "Rp 0"', () {
      expect(formatRupiah(0), 'Rp 0');
    });

    test('di bawah ribuan tanpa pemisah', () {
      expect(formatRupiah(999), 'Rp 999');
      expect(formatRupiah(500), 'Rp 500');
    });

    test('pemisah ribuan titik', () {
      expect(formatRupiah(1000), 'Rp 1.000');
      expect(formatRupiah(999999), 'Rp 999.999');
      expect(formatRupiah(1000000), 'Rp 1.000.000');
      expect(formatRupiah(18500000), 'Rp 18.500.000');
      expect(formatRupiah(1234567890), 'Rp 1.234.567.890');
    });

    test('negatif diawali "-Rp "', () {
      expect(formatRupiah(-7230000), '-Rp 7.230.000');
      expect(formatRupiah(-1200000), '-Rp 1.200.000');
    });
  });

  group('formatBersih', () {
    test('nol tanpa tanda "Rp 0"', () {
      expect(formatBersih(0), 'Rp 0');
    });

    test('positif diawali "+Rp "', () {
      expect(formatBersih(11270000), '+Rp 11.270.000');
      expect(formatBersih(500), '+Rp 500');
    });

    test('negatif "-Rp "', () {
      expect(formatBersih(-7230000), '-Rp 7.230.000');
      expect(formatBersih(-500), '-Rp 500');
    });
  });

  group('formatSingkat', () {
    test('di bawah ribuan', () {
      expect(formatSingkat(0), '0');
      expect(formatSingkat(500), '500');
      expect(formatSingkat(999), '999');
    });

    test('rb ribuan', () {
      expect(formatSingkat(1000), '1 rb');
      expect(formatSingkat(925000), '925 rb');
    });

    test('juta', () {
      expect(formatSingkat(1000000), '1 jt');
      expect(formatSingkat(4200000), '4,2 jt');
      expect(formatSingkat(4625000), '4,6 jt');
      expect(formatSingkat(18500000), '18,5 jt');
    });

    test('miliar', () {
      expect(formatSingkat(1000000000), '1 miliar');
      expect(formatSingkat(1234567890), '1,2 miliar');
    });

    test('pembulatan dan penghapusan ",0"', () {
      expect(formatSingkat(1250000), '1,3 jt');
      expect(formatSingkat(5000000), '5 jt');
    });

    test('negatif', () {
      expect(formatSingkat(-7230000), '-7,2 jt');
      expect(formatSingkat(-500), '-500');
    });

    test('tanda positif "-"', () {
      expect(formatSingkat(4200000, tanda: true), '+4,2 jt');
      expect(formatSingkat(1000000, tanda: true), '+1 jt');
    });

    test('tanda positif dan nol', () {
      expect(formatSingkat(0, tanda: true), '0');
      expect(formatSingkat(-7230000, tanda: true), '-7,2 jt');
    });

    test('kasus batas', () {
      expect(formatSingkat(999999), '1000 rb');
      expect(formatSingkat(1000000), '1 jt');
    });
  });

  group('formatPersen', () {
    test('dibulatkan ke bilangan bulat', () {
      expect(formatPersen(40), '40%');
      expect(formatPersen(39.6), '40%');
      expect(formatPersen(40.4), '40%');
      expect(formatPersen(0), '0%');
      expect(formatPersen(100), '100%');
      expect(formatPersen(26.5), '27%');
    });
  });

  group('namaBulan', () {
    test('Indonesia 1-12', () {
      expect(namaBulan(1), 'Januari');
      expect(namaBulan(10), 'Oktober');
      expect(namaBulan(12), 'Desember');
    });
  });

  group('namaBulanTahun', () {
    test('gabung nama + tahun', () {
      expect(namaBulanTahun(2026, 10), 'Oktober 2026');
      expect(namaBulanTahun(2026, 1), 'Januari 2026');
    });
  });
}
