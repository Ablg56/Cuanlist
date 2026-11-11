import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/models.dart';
import 'package:cuanlist/report/fake_report_repository.dart';

void main() {
  FakeReportRepository repo = FakeReportRepository();

  setUp(() {
    repo = FakeReportRepository();
  });

  final int nowYear = DateTime.now().year;
  final int nowMonth = DateTime.now().month;

  group('FakeReportRepository - bulan berjalan', () {
    test('income 18.500.000, expense 7.230.000, net 11.270.000', () async {
      final report = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: nowYear,
        month: nowMonth,
      );

      expect(report.income, 18500000);
      expect(report.expense, 7230000);
      expect(report.net, 11270000);
    });

    test('pemasukan per minggu sesuai: 4.200.000 / 5.100.000 / 3.800.000 / 5.400.000', () async {
      final report = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: nowYear,
        month: nowMonth,
      );

      final incomeByWeek = <int, int>{};
      for (final t in report.transactions) {
        if (t.type == TxType.income) {
          final day = t.date.day;
          int minggu;
          if (day <= 7) {
            minggu = 1;
          } else if (day <= 14) {
            minggu = 2;
          } else if (day <= 21) {
            minggu = 3;
          } else {
            minggu = 4;
          }
          incomeByWeek[minggu] = (incomeByWeek[minggu] ?? 0) + t.amount;
        }
      }

      expect(incomeByWeek[1], 4200000);
      expect(incomeByWeek[2], 5100000);
      expect(incomeByWeek[3], 3800000);
      expect(incomeByWeek[4], 5400000);
    });

    test('expenseByCategory sesuai dan jumlah transaksi per kategori', () async {
      final report = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: nowYear,
        month: nowMonth,
      );

      expect(report.expenseByCategory['Makanan & Minuman'], 2890000);
      expect(report.expenseByCategory['Tagihan & Utilitas'], 1950000);
      expect(report.expenseByCategory['Belanja & Lifestyle'], 1450000);
      expect(report.expenseByCategory['Transportasi'], 940000);

      final nonTransfer = report.transactions.where((t) => !t.isTransfer).toList();
      expect(
        nonTransfer.where((t) => t.categoryId == 'c1').length,
        42,
        reason: 'Makanan & Minuman harus 42 transaksi',
      );
      expect(
        nonTransfer.where((t) => t.categoryId == 'c2').length,
        6,
        reason: 'Tagihan & Utilitas harus 6 transaksi',
      );
      expect(
        nonTransfer.where((t) => t.categoryId == 'c3').length,
        14,
        reason: 'Belanja & Lifestyle harus 14 transaksi',
      );
      expect(
        nonTransfer.where((t) => t.categoryId == 'c4').length,
        19,
        reason: 'Transportasi harus 19 transaksi',
      );
    });

    test('transfer tidak ikut dalam income/expense', () async {
      final report = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: nowYear,
        month: nowMonth,
      );

      final transferCount =
          report.transactions.where((t) => t.isTransfer).length;
      expect(transferCount, 0,
          reason: 'Transfer tidak boleh ikut dalam laporan');
    });
  });

  group('FakeReportRepository - variasi bulan', () {
    test('1 bulan lalu: defisit (pengeluaran > pemasukan)', () async {
      final bulanLalu = DateTime(nowYear, nowMonth - 1, 1);
      final report = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: bulanLalu.year,
        month: bulanLalu.month,
      );

      expect(report.expense, greaterThan(report.income),
          reason: '1 bulan lalu harus defisit');
    });

    test('2 bulan lalu: hanya satu kategori pengeluaran', () async {
      final bulan2Lalu = DateTime(nowYear, nowMonth - 2, 1);
      final report = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: bulan2Lalu.year,
        month: bulan2Lalu.month,
      );

      final kategoriCount = report.expenseByCategory.length;
      expect(kategoriCount, 1,
          reason: '2 bulan lalu harus hanya 1 kategori, ditemukan $kategoriCount');
      expect(report.expenseByCategory.keys.first, 'Makanan & Minuman');
    });

    test('3 bulan lalu: lebih dari 5 kategori pengeluaran', () async {
      final bulan3Lalu = DateTime(nowYear, nowMonth - 3, 1);
      final report = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: bulan3Lalu.year,
        month: bulan3Lalu.month,
      );

      final kategoriCount = report.expenseByCategory.length;
      expect(kategoriCount, greaterThan(5),
          reason: '3 bulan lalu harus >5 kategori, ditemukan $kategoriCount');
    });

    test('4 bulan lalu: gagal pertama kali lalu sukses', () async {
      final bulan4Lalu = DateTime(nowYear, nowMonth - 4, 1);

      // Pertama kali: gagal
      expect(
        () async =>
            await repo.loadReport(
              walletIds: ['w1', 'w2', 'w3'],
              year: bulan4Lalu.year,
              month: bulan4Lalu.month,
            ),
        throwsException,
      );

      // Kedua kali: sukses
      final report = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: bulan4Lalu.year,
        month: bulan4Lalu.month,
      );
      expect(report, isNotNull);
    });

    test('lebih lama dari 4 bulan: laporan kosong', () async {
      final bulanLama = DateTime(nowYear, nowMonth - 5, 1);
      final report = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: bulanLama.year,
        month: bulanLama.month,
      );

      expect(report.income, 0);
      expect(report.expense, 0);
      expect(report.transactions, isEmpty);
      expect(report.expenseByCategory, isEmpty);
    });
  });

  group('FakeReportRepository - filter', () {
    test('filter dompet: jumlah income tiap dompet = total, tiap dompet < total',
        () async {
      final semuaReport = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: nowYear,
        month: nowMonth,
      );

      var jumlahIncome = 0;
      for (final walletId in ['w1', 'w2', 'w3']) {
        final satuDompet = await repo.loadReport(
          walletIds: [walletId],
          year: nowYear,
          month: nowMonth,
        );

        expect(
          satuDompet.income,
          greaterThan(0),
          reason: 'Dompet $walletId harus punya pemasukan',
        );
        expect(
          satuDompet.expense,
          greaterThan(0),
          reason: 'Dompet $walletId harus punya pengeluaran',
        );
        expect(
          satuDompet.income,
          lessThan(semuaReport.income),
          reason: 'Income dompet $walletId harus < total semua dompet',
        );
        expect(
          satuDompet.expense,
          lessThan(semuaReport.expense),
          reason: 'Expense dompet $walletId harus < total semua dompet',
        );
        expect(
          satuDompet.net,
          satuDompet.income - satuDompet.expense,
          reason: 'net harus income - expense untuk dompet $walletId',
        );

        jumlahIncome += satuDompet.income;
      }

      expect(
        jumlahIncome,
        semuaReport.income,
        reason: 'Jumlah income seluruh dompet harus sama dengan total',
      );
    });

    test('filter kategori pengeluaran: expense = nominal kategori, income = 0',
        () async {
      final hanyaMakanan = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: nowYear,
        month: nowMonth,
        categoryIds: {'c1'},
      );

      expect(hanyaMakanan.expenseByCategory.keys, hasLength(1));
      expect(hanyaMakanan.expenseByCategory['Makanan & Minuman'], 2890000);
      expect(
        hanyaMakanan.expense,
        2890000,
        reason: 'Dengan satu kategori, expense harus sama dengan total kategori itu',
      );
      expect(
        hanyaMakanan.income,
        0,
        reason: 'Filter kategori pengeluaran tidak boleh ada income',
      );

      final nonTransfer =
          hanyaMakanan.transactions.where((t) => !t.isTransfer).toList();
      expect(
        nonTransfer.length,
        42,
        reason: 'Makanan & Minuman harus 42 transaksi',
      );
      expect(
        nonTransfer.every((t) => t.categoryId == 'c1'),
        isTrue,
        reason: 'Semua transaksi harus kategori Makanan & Minuman',
      );
    });

    test('filter kategori pemasukan: expense = 0', () async {
      final hanyaGaji = await repo.loadReport(
        walletIds: ['w1', 'w2', 'w3'],
        year: nowYear,
        month: nowMonth,
        categoryIds: {'c5'},
      );

      expect(
        hanyaGaji.expense,
        0,
        reason: 'Filter kategori pemasukan tidak boleh ada expense',
      );
      expect(hanyaGaji.expenseByCategory, isEmpty);
      expect(
        hanyaGaji.income,
        greaterThan(0),
        reason: 'Kategori Gaji harus punya pemasukan',
      );
      expect(
        hanyaGaji.transactions.every((t) => t.categoryId == 'c5'),
        isTrue,
        reason: 'Semua transaksi harus kategori Gaji',
      );
    });
  });
}
