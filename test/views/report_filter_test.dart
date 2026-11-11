import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/models.dart';
import 'package:cuanlist/report/report_filter.dart';

final List<Wallet> _wallets = [
  Wallet(
    id: 'w1',
    name: 'Tunai',
    type: 'cash',
    balance: 0,
    ownerId: 'u1',
    members: {'u1': 'owner'},
    memberIds: ['u1'],
  ),
  Wallet(
    id: 'w2',
    name: 'Bank',
    type: 'bank',
    balance: 0,
    ownerId: 'u1',
    members: {'u1': 'owner'},
    memberIds: ['u1'],
  ),
  Wallet(
    id: 'w3',
    name: 'E-wallet',
    type: 'ewallet',
    balance: 0,
    ownerId: 'u1',
    members: {'u1': 'owner'},
    memberIds: ['u1'],
  ),
];

void main() {
  group('ReportFilter', () {
    test('none: kedua set kosong, isActive false', () {
      final f = ReportFilter.none();
      expect(f.walletIds, isEmpty);
      expect(f.categoryIds, isEmpty);
      expect(f.isActive, isFalse);
    });

    test('hanya wallet aktif', () {
      final f = ReportFilter(walletIds: {'w1'});
      expect(f.isActive, isTrue);
    });

    test('hanya kategori aktif', () {
      final f = ReportFilter(categoryIds: {'c1'});
      expect(f.isActive, isTrue);
    });

    test('copyWith kosongkan semua set', () {
      final f = ReportFilter(walletIds: {'w1'}, categoryIds: {'c1'});
      final kosong =
          f.copyWith(walletIds: <String>{}, categoryIds: <String>{});
      expect(kosong, ReportFilter.none());
      expect(kosong.isActive, isFalse);
    });

    test('copyWith ganti satu set', () {
      final f = ReportFilter(walletIds: {'w1'});
      final g = f.copyWith(categoryIds: {'c2'});
      expect(g.walletIds, {'w1'});
      expect(g.categoryIds, {'c2'});
      expect(g, ReportFilter(walletIds: {'w1'}, categoryIds: {'c2'}));
    });

    test('copyWith _Sama tidak mengubah field', () {
      final f = ReportFilter(walletIds: {'w1'}, categoryIds: {'c1'});
      final g = f.copyWith();
      expect(g, f);
    });

    test('equals dan hashCode dengan set yang sama', () {
      expect(
        ReportFilter(walletIds: {'w1', 'w2'}),
        ReportFilter(walletIds: {'w2', 'w1'}),
      );
      expect(
        ReportFilter(walletIds: {'w1', 'w2'}).hashCode,
        ReportFilter(walletIds: {'w2', 'w1'}).hashCode,
      );
      expect(
        ReportFilter(walletIds: {'w1'}) != ReportFilter(walletIds: {'w2'}),
        true,
      );
      expect(
        ReportFilter(categoryIds: {'c1'}) != ReportFilter(categoryIds: {'c2'}),
        true,
      );
    });

    test('toString', () {
      expect(
        ReportFilter(walletIds: {'w1'}).toString(),
        contains('walletIds: {w1}'),
      );
    });
  });

  group('toggleSelection', () {
    test('kosong + tambah item -> set berisi item', () {
      final hasil = toggleSelection(<String>{}, 'w1', ['w1', 'w2', 'w3']);
      expect(hasil, {'w1'});
    });

    test('set berisi item + hapus item -> kosong', () {
      final hasil = toggleSelection({'w1'}, 'w1', ['w1', 'w2', 'w3']);
      expect(hasil, isEmpty);
    });

    test('set berisi item lain -> tambah item baru', () {
      final hasil = toggleSelection({'w1'}, 'w2', ['w1', 'w2', 'w3']);
      expect(hasil, {'w1', 'w2'});
    });

    test('semua item terpilih + tambah item terakhir -> kosong (Semua)', () {
      final hasil = toggleSelection({'w1', 'w2'}, 'w3', ['w1', 'w2', 'w3']);
      expect(hasil, isEmpty);
    });

    test('satu item total + pilih item itu -> kosong (Semua)', () {
      final hasil = toggleSelection(<String>{}, 'w1', ['w1']);
      expect(hasil, isEmpty);
    });
  });

  group('selectAll', () {
    test('kembalikan set kosong (Semua)', () {
      expect(selectAll(['w1', 'w2', 'w3']), isEmpty);
    });
  });

  group('walletIdsFor', () {
    test('walletIds kosong -> semua id dompet', () {
      expect(
        walletIdsFor(ReportFilter.none(), _wallets),
        ['w1', 'w2', 'w3'],
      );
    });

    test('walletIds sebagian -> irisan dengan dompet yang ada', () {
      expect(
        walletIdsFor(ReportFilter(walletIds: {'w1', 'w3'}), _wallets),
        ['w1', 'w3'],
      );
    });

    test('walletIds ada tapi dompet hilang -> semua id dompet', () {
      expect(
        walletIdsFor(ReportFilter(walletIds: {'w999'}), _wallets),
        ['w1', 'w2', 'w3'],
      );
    });

    test('walletIds sebagian hilang -> hanya yang ada', () {
      expect(
        walletIdsFor(ReportFilter(walletIds: {'w1', 'w999'}), _wallets),
        ['w1'],
      );
    });

    test('daftar dompet kosong -> hasil kosong', () {
      expect(walletIdsFor(ReportFilter.none(), <Wallet>[]), <String>[]);
    });
  });
}
