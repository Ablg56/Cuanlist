import 'package:cuanlist/utils/greeting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('timeGreeting', () {
    test('malam 00.00', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 0, 0)), 'Malam');
    });
    test('malam 03.59', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 3, 59)), 'Malam');
    });
    test('pagi 04.00', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 4, 0)), 'Pagi');
    });
    test('pagi 10.59', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 10, 59)), 'Pagi');
    });
    test('siang 11.00', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 11, 0)), 'Siang');
    });
    test('siang 14.59', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 14, 59)), 'Siang');
    });
    test('sore 15.00', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 15, 0)), 'Sore');
    });
    test('sore 17.59', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 17, 59)), 'Sore');
    });
    test('malam 18.00', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 18, 0)), 'Malam');
    });
    test('malam 23.59', () {
      expect(timeGreeting(DateTime(2026, 11, 14, 23, 59)), 'Malam');
    });
    test('formal pagi', () {
      expect(
        timeGreeting(DateTime(2026, 11, 14, 8, 0), formal: true),
        'Selamat pagi',
      );
    });
    test('formal sore', () {
      expect(
        timeGreeting(DateTime(2026, 11, 14, 16, 0), formal: true),
        'Selamat sore',
      );
    });
  });

  group('firstName', () {
    test('Abil Faroj Nur Yahya -> Abil', () {
      expect(firstName('Abil Faroj Nur Yahya'), 'Abil');
    });
    test('spasi di tepi -> Abil', () {
      expect(firstName('  Abil  '), 'Abil');
    });
    test('satu kata -> Abil', () {
      expect(firstName('Abil'), 'Abil');
    });
    test('kosong -> string kosong', () {
      expect(firstName(''), '');
    });
    test('hanya spasi -> string kosong', () {
      expect(firstName('   '), '');
    });
    test('inisial dengan titik dilewati -> Abil', () {
      expect(firstName('M. Abil'), 'Abil');
    });
    test('Dr. dengan titik dilewati -> Abil', () {
      expect(firstName('Dr. Abil Faroj'), 'Abil');
    });
    test('satu huruf tanpa kata berikutnya -> A', () {
      expect(firstName('A'), 'A');
    });
    test('Muhammad Felix tetap Muhammad', () {
      expect(firstName('Muhammad Felix'), 'Muhammad');
    });
    test('spasi ganda -> Abil', () {
      expect(firstName('Abil   Faroj'), 'Abil');
    });
  });

  group('contextLine', () {
    test('tanggal 1 awal bulan', () {
      expect(contextLine(DateTime(2026, 11, 1)), 'Awal bulan, saatnya atur anggaran');
    });
    test('tanggal 2 awal bulan', () {
      expect(contextLine(DateTime(2026, 11, 2)), 'Awal bulan, saatnya atur anggaran');
    });
    test('tanggal 3 awal bulan', () {
      expect(contextLine(DateTime(2026, 11, 3)), 'Awal bulan, saatnya atur anggaran');
    });
    test('tanggal 24 bukan akhir bulan', () {
      expect(
        contextLine(DateTime(2026, 11, 24)),
        isNot('Menjelang akhir bulan, tetap hemat ya'),
      );
    });
    test('tanggal 25 akhir bulan', () {
      expect(
        contextLine(DateTime(2026, 11, 25)),
        'Menjelang akhir bulan, tetap hemat ya',
      );
    });
    test('tanggal 28 Sabtu akhir bulan menang', () {
      expect(
        contextLine(DateTime(2026, 11, 28)),
        'Menjelang akhir bulan, tetap hemat ya',
      );
    });
    test('Sabbo pertengahan bulan', () {
      expect(
        contextLine(DateTime(2026, 11, 14)),
        'Akhir pekan, jangan lupa catat jajanmu',
      );
    });
    test('Minggu pertengahan bulan', () {
      expect(
        contextLine(DateTime(2026, 11, 15)),
        'Akhir pekan, jangan lupa catat jajanmu',
      );
    });
    test('hari biasa menghasilkan tip dari daftar', () {
      final hasil = contextLine(DateTime(2026, 11, 10));
      expect(hasil, isNotEmpty);
      expect(hasil, isNot(RegExp(r'\d')));
    });
    test('dua hari berurutan menghasilkan tip berbeda', () {
      final t1 = contextLine(DateTime(2026, 11, 10));
      final t2 = contextLine(DateTime(2026, 11, 11));
      expect(t1, isNot(t2));
    });
    test('tanggal sama selalu hasil sama', () {
      final t1 = contextLine(DateTime(2026, 11, 10));
      final t2 = contextLine(DateTime(2026, 11, 10));
      expect(t1, t2);
    });
    test('semua tip dari contextLine pada hari biasa tidak memuat digit', () {
      for (final h in <int>[1, 2, 3, 4, 5]) {
        final d = DateTime(2026, 11, h);
        final hasil = contextLine(d);
        expect(hasil, isNotEmpty);
        expect(hasil, isNot(RegExp(r'\d')));
      }
    });
  });
}

