import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/models.dart';
import 'package:cuanlist/utils/transaksi_helper.dart';
import 'package:cuanlist/views/laporan_widgets/category_breakdown.dart';

void main() {
  group('categoryCount', () {
    test('jumlah kategori sebenarnya', () {
      expect(
        categoryCount({'Makanan & Minuman': 100, 'Tagihan': 200}),
        2,
      );
      expect(categoryCount(<String, int>{}), 0);
    });
  });

  group('buildCategoryRows', () {
    CuanTransaction tx({
      required String categoryName,
      required String type,
      bool transfer = false,
    }) {
      return CuanTransaction(
        id: 'tx_${type}_$categoryName',
        walletId: 'w1',
        type: type,
        amount: 1000,
        categoryId: 'c1',
        categoryName: categoryName,
        date: DateTime(2026, 10, 5),
        createdBy: 'test',
        direction: transfer ? 'out' : null,
        transferId: transfer ? 't' : null,
      );
    }

    test('data desain: empat kategori, urut nominal terbesar', () {
      final expenseByCategory = <String, int>{
        'Makanan & Minuman': 2890000,
        'Tagihan & Utilitas': 1950000,
        'Belanja & Lifestyle': 1450000,
        'Transportasi': 940000,
      };
      final txs = <CuanTransaction>[
        ...List.generate(42, (_) => tx(categoryName: 'Makanan & Minuman', type: TxType.expense)),
        ...List.generate(6, (_) => tx(categoryName: 'Tagihan & Utilitas', type: TxType.expense)),
        ...List.generate(14, (_) => tx(categoryName: 'Belanja & Lifestyle', type: TxType.expense)),
        ...List.generate(19, (_) => tx(categoryName: 'Transportasi', type: TxType.expense)),
      ];

      final rows = buildCategoryRows(expenseByCategory, txs);
      expect(rows.length, 4);
      expect(categoryCount(expenseByCategory), 4);

      expect(rows[0].name, 'Makanan & Minuman');
      expect(rows[0].amount, 2890000);
      expect(rows[0].count, 42);
      expect(rows[0].percent, 40);
      expect(rows[0].isOther, false);

      expect(rows[1].name, 'Tagihan & Utilitas');
      expect(rows[1].amount, 1950000);
      expect(rows[1].count, 6);
      expect(rows[1].percent, 27);

      expect(rows[2].name, 'Belanja & Lifestyle');
      expect(rows[2].amount, 1450000);
      expect(rows[2].count, 14);
      expect(rows[2].percent, 20);

      expect(rows[3].name, 'Transportasi');
      expect(rows[3].amount, 940000);
      expect(rows[3].count, 19);
      expect(rows[3].percent, 13);
    });

    test('tepat 5 kategori tidak digabung', () {
      final expenseByCategory = <String, int>{
        'A': 500,
        'B': 400,
        'C': 300,
        'D': 200,
        'E': 100,
      };
      final txs = <CuanTransaction>[
        tx(categoryName: 'A', type: TxType.expense),
        tx(categoryName: 'B', type: TxType.expense),
        tx(categoryName: 'C', type: TxType.expense),
        tx(categoryName: 'D', type: TxType.expense),
        tx(categoryName: 'E', type: TxType.expense),
      ];
      final rows = buildCategoryRows(expenseByCategory, txs);
      expect(rows.length, 5);
      expect(rows.any((r) => r.isOther), isFalse);
    });

    test('7 kategori menjadi 4 + Lainnya', () {
      final expenseByCategory = <String, int>{
        'K1': 7000,
        'K2': 6000,
        'K3': 5000,
        'K4': 4000,
        'K5': 3000,
        'K6': 2000,
        'K7': 1000,
      };
      // K1..K7 masing-masing punya count = amount/1000 (7,6,5,4,3,2,1)
      final txs = <CuanTransaction>[
        ...List.generate(7, (_) => tx(categoryName: 'K1', type: TxType.expense)),
        ...List.generate(6, (_) => tx(categoryName: 'K2', type: TxType.expense)),
        ...List.generate(5, (_) => tx(categoryName: 'K3', type: TxType.expense)),
        ...List.generate(4, (_) => tx(categoryName: 'K4', type: TxType.expense)),
        ...List.generate(3, (_) => tx(categoryName: 'K5', type: TxType.expense)),
        ...List.generate(2, (_) => tx(categoryName: 'K6', type: TxType.expense)),
        ...List.generate(1, (_) => tx(categoryName: 'K7', type: TxType.expense)),
      ];

      final rows = buildCategoryRows(expenseByCategory, txs);
      expect(rows.length, 5); // 4 teratas + Lainnya
      expect(rows[0].name, 'K1');
      expect(rows[0].amount, 7000);
      expect(rows[3].name, 'K4');
      expect(rows[3].amount, 4000);
      expect(rows[4].name, 'Lainnya');
      expect(rows[4].isOther, true);
      expect(rows[4].amount, 6000); // 3000+2000+1000
      expect(rows[4].count, 6); // 3+2+1
      expect(rows[4].percent, 21);
      expect(categoryCount(expenseByCategory), 7);
    });

    test('transfer tidak dihitung dalam count', () {
      final expenseByCategory = <String, int>{'Makanan': 1000};
      final txs = <CuanTransaction>[
        tx(categoryName: 'Makanan', type: TxType.expense),
        tx(categoryName: 'Makanan', type: TxType.transfer, transfer: true),
        tx(categoryName: 'Makanan', type: TxType.income),
      ];
      final rows = buildCategoryRows(expenseByCategory, txs);
      expect(rows[0].count, 1);
    });

    test('kategori tunggal 100%', () {
      final expenseByCategory = <String, int>{'Satu': 5000};
      final txs = <CuanTransaction>[
        tx(categoryName: 'Satu', type: TxType.expense),
      ];
      final rows = buildCategoryRows(expenseByCategory, txs);
      expect(rows[0].percent, 100);
    });

    test('total 0 -> percent 0', () {
      final expenseByCategory = <String, int>{'A': 0};
      final rows = buildCategoryRows(expenseByCategory, <CuanTransaction>[]);
      expect(rows[0].percent, 0);
    });

    test('kunci "Tanpa kategori" untuk transaksi tanpa categoryName', () {
      final expenseByCategory = <String, int>{'Tanpa kategori': 500};
      final txs = <CuanTransaction>[
        CuanTransaction(
          id: 'tx_nocat',
          walletId: 'w1',
          type: TxType.expense,
          amount: 500,
          categoryId: null,
          categoryName: null,
          date: DateTime(2026, 10, 5),
          createdBy: 'test',
        ),
      ];
      final rows = buildCategoryRows(expenseByCategory, txs);
      expect(rows[0].name, 'Tanpa kategori');
      expect(rows[0].count, 1);
    });

    test('seri nominal sama diurutkan nama', () {
      final expenseByCategory = <String, int>{'Zebra': 500, 'Alpha': 500};
      final txs = <CuanTransaction>[
        tx(categoryName: 'Zebra', type: TxType.expense),
        tx(categoryName: 'Alpha', type: TxType.expense),
      ];
      final rows = buildCategoryRows(expenseByCategory, txs);
      expect(rows[0].name, 'Alpha');
      expect(rows[1].name, 'Zebra');
    });
  });

  group('iconForCategory', () {
    test('sama dengan TransactionHelper.getIcon untuk setiap nama kategori',
        () {
      final nama = <String>[
        'Makanan & Minuman',
        'Tagihan & Utilitas',
        'Belanja & Lifestyle',
        'Transportasi',
        'Gaji',
        'Uang saku',
        'Freelance',
        'Hiburan',
        'Kesehatan',
        'Pendidikan',
        'Tanpa kategori',
      ];
      for (final n in nama) {
        expect(
          iconForCategory(n),
          TransactionHelper.getIcon(n),
          reason: 'ikon $n harus sama dengan history',
        );
      }
    });

    test('tidak peka huruf besar-kecil dan abaikan spasi di tepi', () {
      expect(
        iconForCategory('  MAKANAN & MINUMAN  '),
        TransactionHelper.getIcon('makanan & minuman'),
      );
      expect(
        iconForCategory('Tagihan & Utilitas'),
        TransactionHelper.getIcon('TAGIHAN & UTILITAS'),
      );
      expect(
        iconForCategory(' Transportasi '),
        TransactionHelper.getIcon('transportasi'),
      );
    });
  });
}
