import 'dart:async';

import '../models.dart';
import 'report_repository.dart';

/// Implementasi tiruan [ReportRepository] untuk pengembangan Tahap 1.
/// Semua method menunggu sekitar 600 ms (Future.delayed) agar loading terlihat.
/// Data dibuat dari daftar CuanTransaction deterministik (tanpa Random).
class FakeReportRepository implements ReportRepository {
  int _callCountBulan4 = 0; // Track pemanggilan pertama ke 4 bulan lalu

  final String _createdBy = 'system_fake';

  final List<Wallet> _wallets = [
    Wallet(
      id: 'w1',
      name: 'Tunai',
      type: WalletType.cash,
      balance: 0,
      ownerId: 'u1',
      members: {'u1': Role.owner},
      memberIds: ['u1'],
    ),
    Wallet(
      id: 'w2',
      name: 'Rekening Bank',
      type: WalletType.bank,
      balance: 0,
      ownerId: 'u1',
      members: {'u1': Role.owner},
      memberIds: ['u1'],
    ),
    Wallet(
      id: 'w3',
      name: 'E-wallet',
      type: WalletType.ewallet,
      balance: 0,
      ownerId: 'u1',
      members: {'u1': Role.owner},
      memberIds: ['u1'],
    ),
  ];

  final List<CuanCategory> _categories = [
    CuanCategory(id: 'c1', name: 'Makanan & Minuman', type: TxType.expense),
    CuanCategory(id: 'c2', name: 'Tagihan & Utilitas', type: TxType.expense),
    CuanCategory(id: 'c3', name: 'Belanja & Lifestyle', type: TxType.expense),
    CuanCategory(id: 'c4', name: 'Transportasi', type: TxType.expense),
    CuanCategory(id: 'c5', name: 'Gaji', type: TxType.income),
    CuanCategory(id: 'c6', name: 'Uang saku', type: TxType.income),
    CuanCategory(id: 'c7', name: 'Freelance', type: TxType.income),
    // Tambahan untuk variasi 3 bulan lalu (>5 kategori)
    CuanCategory(id: 'c8', name: 'Hiburan', type: TxType.expense),
    CuanCategory(id: 'c9', name: 'Kesehatan', type: TxType.expense),
    CuanCategory(id: 'c10', name: 'Pendidikan', type: TxType.expense),
  ];

  @override
  Future<List<Wallet>> loadWallets() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return List.unmodifiable(_wallets);
  }

  @override
  Future<List<CuanCategory>> loadCategories() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return List.unmodifiable(_categories);
  }

  @override
  Future<CashflowReport> loadReport({
    required List<String> walletIds,
    required int year,
    required int month,
    Set<String> categoryIds = const {},
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final now = DateTime.now();
    final monthDiff = (now.year - year) * 12 + (now.month - month);

    // 4 bulan lalu: gagal pemanggilan pertama, sukses pada berikutnya
    if (monthDiff == 4) {
      _callCountBulan4++;
      if (_callCountBulan4 == 1) {
        throw Exception('Gagal memuat laporan (percobaan pertama)');
      }
    }

    // Lebih dari 4 bulan lalu: laporan kosong
    if (monthDiff > 4) {
      return const CashflowReport(
        income: 0,
        expense: 0,
        expenseByCategory: {},
        netByDay: {},
        transactions: [],
      );
    }

    // Bangun daftar transaksi deterministik untuk bulan target
    final allTx = _buildTransactions(year, month);

    // Filter walletIds
    final filteredByWallet =
        allTx.where((t) => walletIds.contains(t.walletId)).toList();

    // Filter categoryIds
    final filteredTx = categoryIds.isEmpty
        ? filteredByWallet
        : filteredByWallet
            .where((t) => categoryIds.contains(t.categoryId ?? ''))
            .toList();

    // Pisahkan transfer (TIDAK dihitung sebagai income/expense)
    final nonTransferTx = filteredTx.where((t) => !t.isTransfer).toList();

    // Hitung CashflowReport dari daftar (sama seperti CuanlistDb.buildReport)
    var income = 0;
    var expense = 0;
    final byCat = <String, int>{};
    final byDay = <DateTime, int>{};

    for (final t in nonTransferTx) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      byDay[day] = (byDay[day] ?? 0) + t.signedAmount;
      if (t.type == TxType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
        final key = t.categoryName ?? 'Tanpa kategori';
        byCat[key] = (byCat[key] ?? 0) + t.amount;
      }
    }

    // Urutkan terbaru dulu
    final sortedTx = List<CuanTransaction>.from(nonTransferTx)
      ..sort((a, b) => b.date.compareTo(a.date));

    return CashflowReport(
      income: income,
      expense: expense,
      expenseByCategory: byCat,
      netByDay: byDay,
      transactions: sortedTx,
    );
  }

  /// Bangun daftar CuanTransaction deterministik untuk bulan [year]/[month].
  List<CuanTransaction> _buildTransactions(int year, int month) {
    final now = DateTime.now();
    final isCurrent = year == now.year && month == now.month;

    if (!isCurrent) {
      return _buildVariationTransactions(year, month, now);
    }

    final txs = <CuanTransaction>[];
    final createdBy = _createdBy;

    // ===== PEMASUKAN (total 18.500.000) =====
    // Per minggu: 4.200.000 / 5.100.000 / 3.800.000 / 5.400.000
    txs.addAll(_buatPemasukanMinggu(
      year: year,
      month: month,
      minggu: 1,
      tglMulai: 1,
      tglAkhir: 7,
      nominal: 4200000,
      walletId1: 'w2',
      walletId2: 'w1',
      kategori1Id: 'c5',
      kategori1Nama: 'Gaji',
      nominal1: 2100000,
      kategori2Id: 'c6',
      kategori2Nama: 'Uang saku',
      nominal2: 2100000,
      createdBy: createdBy,
    ));
    txs.addAll(_buatPemasukanMinggu(
      year: year,
      month: month,
      minggu: 2,
      tglMulai: 8,
      tglAkhir: 14,
      nominal: 5100000,
      walletId1: 'w2',
      walletId2: 'w3',
      kategori1Id: 'c5',
      kategori1Nama: 'Gaji',
      nominal1: 2550000,
      kategori2Id: 'c7',
      kategori2Nama: 'Freelance',
      nominal2: 2550000,
      createdBy: createdBy,
    ));
    txs.addAll(_buatPemasukanMinggu(
      year: year,
      month: month,
      minggu: 3,
      tglMulai: 15,
      tglAkhir: 21,
      nominal: 3800000,
      walletId1: 'w1',
      walletId2: 'w3',
      kategori1Id: 'c5',
      kategori1Nama: 'Gaji',
      nominal1: 1900000,
      kategori2Id: 'c6',
      kategori2Nama: 'Uang saku',
      nominal2: 1900000,
      createdBy: createdBy,
    ));
    txs.addAll(_buatPemasukanMinggu(
      year: year,
      month: month,
      minggu: 4,
      tglMulai: 22,
      tglAkhir: DateTime(year, month + 1, 0).day,
      nominal: 5400000,
      walletId1: 'w2',
      walletId2: 'w1',
      kategori1Id: 'c5',
      kategori1Nama: 'Gaji',
      nominal1: 2700000,
      kategori2Id: 'c7',
      kategori2Nama: 'Freelance',
      nominal2: 2700000,
      createdBy: createdBy,
    ));

    // ===== PENGELUARAN (total 7.230.000) =====
    // Per minggu mendekati: 1.300.000 / 1.800.000 / 3.000.000 / 1.130.000

    // Makanan & Minuman: 2.890.000 (42 tx) -> 400k/600k/1.000k/890k
    txs.addAll(_buatKategori(
      walletId: 'w1',
      categoryId: 'c1',
      categoryName: 'Makanan & Minuman',
      totalNominal: 400000,
      jumlah: 10,
      tglMulai: 1,
      tglAkhir: 7,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w1',
      categoryId: 'c1',
      categoryName: 'Makanan & Minuman',
      totalNominal: 600000,
      jumlah: 10,
      tglMulai: 8,
      tglAkhir: 14,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w2',
      categoryId: 'c1',
      categoryName: 'Makanan & Minuman',
      totalNominal: 1000000,
      jumlah: 12,
      tglMulai: 15,
      tglAkhir: 21,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w3',
      categoryId: 'c1',
      categoryName: 'Makanan & Minuman',
      totalNominal: 890000,
      jumlah: 10,
      tglMulai: 22,
      tglAkhir: DateTime(year, month + 1, 0).day,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));

    // Tagihan & Utilitas: 1.950.000 (6 tx) -> 300k/500k/800k/350k
    txs.addAll(_buatKategori(
      walletId: 'w1',
      categoryId: 'c2',
      categoryName: 'Tagihan & Utilitas',
      totalNominal: 300000,
      jumlah: 1,
      tglMulai: 1,
      tglAkhir: 7,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w2',
      categoryId: 'c2',
      categoryName: 'Tagihan & Utilitas',
      totalNominal: 500000,
      jumlah: 1,
      tglMulai: 8,
      tglAkhir: 14,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w1',
      categoryId: 'c2',
      categoryName: 'Tagihan & Utilitas',
      totalNominal: 800000,
      jumlah: 2,
      tglMulai: 15,
      tglAkhir: 21,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w3',
      categoryId: 'c2',
      categoryName: 'Tagihan & Utilitas',
      totalNominal: 350000,
      jumlah: 2,
      tglMulai: 22,
      tglAkhir: DateTime(year, month + 1, 0).day,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));

    // Belanja & Lifestyle: 1.450.000 (14 tx) -> 200k/300k/600k/350k
    txs.addAll(_buatKategori(
      walletId: 'w3',
      categoryId: 'c3',
      categoryName: 'Belanja & Lifestyle',
      totalNominal: 200000,
      jumlah: 2,
      tglMulai: 1,
      tglAkhir: 7,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w1',
      categoryId: 'c3',
      categoryName: 'Belanja & Lifestyle',
      totalNominal: 300000,
      jumlah: 2,
      tglMulai: 8,
      tglAkhir: 14,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w2',
      categoryId: 'c3',
      categoryName: 'Belanja & Lifestyle',
      totalNominal: 600000,
      jumlah: 4,
      tglMulai: 15,
      tglAkhir: 21,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w3',
      categoryId: 'c3',
      categoryName: 'Belanja & Lifestyle',
      totalNominal: 350000,
      jumlah: 6,
      tglMulai: 22,
      tglAkhir: DateTime(year, month + 1, 0).day,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));

    // Transportasi: 940.000 (19 tx) -> 200k/400k/200k/140k
    txs.addAll(_buatKategori(
      walletId: 'w1',
      categoryId: 'c4',
      categoryName: 'Transportasi',
      totalNominal: 200000,
      jumlah: 3,
      tglMulai: 1,
      tglAkhir: 7,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w2',
      categoryId: 'c4',
      categoryName: 'Transportasi',
      totalNominal: 400000,
      jumlah: 3,
      tglMulai: 8,
      tglAkhir: 14,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w3',
      categoryId: 'c4',
      categoryName: 'Transportasi',
      totalNominal: 200000,
      jumlah: 6,
      tglMulai: 15,
      tglAkhir: 21,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));
    txs.addAll(_buatKategori(
      walletId: 'w1',
      categoryId: 'c4',
      categoryName: 'Transportasi',
      totalNominal: 140000,
      jumlah: 7,
      tglMulai: 22,
      tglAkhir: DateTime(year, month + 1, 0).day,
      year: year,
      month: month,
      type: TxType.expense,
      createdBy: createdBy,
    ));

    // ===== TRANSFER (2-3 tx, tidak dihitung sebagai income/expense) =====
    txs.add(_buatTransfer(
      year: year,
      month: month,
      tgl: 5,
      fromWalletId: 'w1',
      toWalletId: 'w3',
      nominal: 500000,
      createdBy: createdBy,
    ));
    txs.add(_buatTransfer(
      year: year,
      month: month,
      tgl: 18,
      fromWalletId: 'w2',
      toWalletId: 'w1',
      nominal: 300000,
      createdBy: createdBy,
    ));
    txs.add(_buatTransfer(
      year: year,
      month: month,
      tgl: 28,
      fromWalletId: 'w3',
      toWalletId: 'w2',
      nominal: 200000,
      createdBy: createdBy,
    ));

    _validasiDataBulanBerjalan(txs);

    return txs;
  }

  /// Assert (debug): verifikasi total data tiruan bulan berjalan SEBELUM filter.
  /// Dicek sekali saat daftar lengkap dibuat, sehingga tetap ketat walau laporan
  /// kemudian difilter per dompet/kategori.
  void _validasiDataBulanBerjalan(List<CuanTransaction> txs) {
    final nonTransfer = txs.where((t) => !t.isTransfer).toList();

    var income = 0;
    var expense = 0;
    final byCat = <String, int>{};
    final countByCatId = <String, int>{};

    for (final t in nonTransfer) {
      if (t.type == TxType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
        final key = t.categoryName ?? 'Tanpa kategori';
        byCat[key] = (byCat[key] ?? 0) + t.amount;
        final catId = t.categoryId ?? '';
        countByCatId[catId] = (countByCatId[catId] ?? 0) + 1;
      }
    }

    assert(
      income == 18500000,
      'Income bulan berjalan harus 18.500.000, ditemukan $income',
    );
    assert(
      expense == 7230000,
      'Expense bulan berjalan harus 7.230.000, ditemukan $expense',
    );
    assert(
      byCat['Makanan & Minuman'] == 2890000,
      'Makanan & Minuman harus 2.890.000, ditemukan ${byCat['Makanan & Minuman']}',
    );
    assert(
      byCat['Tagihan & Utilitas'] == 1950000,
      'Tagihan & Utilitas harus 1.950.000, ditemukan ${byCat['Tagihan & Utilitas']}',
    );
    assert(
      byCat['Belanja & Lifestyle'] == 1450000,
      'Belanja & Lifestyle harus 1.450.000, ditemukan ${byCat['Belanja & Lifestyle']}',
    );
    assert(
      byCat['Transportasi'] == 940000,
      'Transportasi harus 940.000, ditemukan ${byCat['Transportasi']}',
    );
    assert(
      countByCatId['c1'] == 42,
      'Makanan & Minuman harus 42 transaksi, ditemukan ${countByCatId['c1']}',
    );
    assert(
      countByCatId['c2'] == 6,
      'Tagihan & Utilitas harus 6 transaksi, ditemukan ${countByCatId['c2']}',
    );
    assert(
      countByCatId['c3'] == 14,
      'Belanja & Lifestyle harus 14 transaksi, ditemukan ${countByCatId['c3']}',
    );
    assert(
      countByCatId['c4'] == 19,
      'Transportasi harus 19 transaksi, ditemukan ${countByCatId['c4']}',
    );

    for (final walletId in ['w1', 'w2', 'w3']) {
      final incomeWallet = nonTransfer
          .where((t) => t.walletId == walletId && t.type == TxType.income)
          .fold<int>(0, (sum, t) => sum + t.amount);
      final expenseWallet = nonTransfer
          .where((t) => t.walletId == walletId && t.type == TxType.expense)
          .fold<int>(0, (sum, t) => sum + t.amount);
      assert(
        incomeWallet > 0,
        'Dompet $walletId harus punya pemasukan bulan berjalan',
      );
      assert(
        expenseWallet > 0,
        'Dompet $walletId harus punya pengeluaran bulan berjalan',
      );
    }
  }

  /// Bangun transaksi pengeluaran untuk satu kategori dalam satu minggu.
  /// Sisa pembulatan ditambahkan ke transaksi terakhir agar total persis.
  List<CuanTransaction> _buatKategori({
    required String walletId,
    required String categoryId,
    required String categoryName,
    required int totalNominal,
    required int jumlah,
    required int tglMulai,
    required int tglAkhir,
    required int year,
    required int month,
    required String type,
    required String createdBy,
  }) {
    final result = <CuanTransaction>[];
    if (jumlah <= 0) return result;

    int sisaNominal = totalNominal;
    int sisaJumlah = jumlah;
    final rangeHari = tglAkhir - tglMulai + 1;

    for (int i = 0; i < jumlah; i++) {
      int nominal;
      if (i == jumlah - 1) {
        nominal = sisaNominal;
      } else {
        int rata2 = sisaNominal ~/ sisaJumlah;
        int variasi = (i % 4) * 3000;
        nominal = rata2 + variasi;
        if (nominal <= 0) nominal = 1000;
        if (nominal > sisaNominal) nominal = sisaNominal ~/ sisaJumlah;
        if (nominal <= 0) nominal = 1;
        sisaNominal -= nominal;
      }
      sisaJumlah--;

      final txDate = DateTime(
        year,
        month,
        tglMulai + ((rangeHari * i) ~/ jumlah),
      );

      result.add(CuanTransaction(
        id: '${categoryName.replaceAll(' ', '_').toLowerCase()}_$i',
        walletId: walletId,
        type: type,
        amount: nominal,
        categoryId: categoryId,
        categoryName: categoryName,
        date: txDate,
        note: categoryName,
        createdBy: createdBy,
      ));
    }

    return result;
  }

  /// Bangun 2 transaksi pemasukan untuk satu minggu.
  /// [walletId1]/[walletId2] menentukan dompet tiap transaksi agar pemasukan
  /// tersebar ke semua dompet (bukan hanya satu).
  List<CuanTransaction> _buatPemasukanMinggu({
    required int year,
    required int month,
    required int minggu,
    required int tglMulai,
    required int tglAkhir,
    required int nominal,
    required String walletId1,
    required String walletId2,
    required String kategori1Id,
    required String kategori1Nama,
    required int nominal1,
    required String kategori2Id,
    required String kategori2Nama,
    required int nominal2,
    required String createdBy,
  }) {
    final result = <CuanTransaction>[];
    final rangeHari = tglAkhir - tglMulai + 1;

    // Transaksi pertama di awal minggu
    result.add(CuanTransaction(
      id: '${kategori1Nama.replaceAll(' ', '_').toLowerCase()}_w${minggu}_1',
      walletId: walletId1,
      type: TxType.income,
      amount: nominal1,
      categoryId: kategori1Id,
      categoryName: kategori1Nama,
      date: DateTime(year, month, tglMulai),
      note: kategori1Nama,
      createdBy: createdBy,
    ));

    // Transaksi kedua di tengah-akhir minggu
    final tgl2 = tglMulai + ((rangeHari * 2) ~/ 3);
    result.add(CuanTransaction(
      id: '${kategori2Nama.replaceAll(' ', '_').toLowerCase()}_w${minggu}_2',
      walletId: walletId2,
      type: TxType.income,
      amount: nominal2,
      categoryId: kategori2Id,
      categoryName: kategori2Nama,
      date: DateTime(year, month, tgl2),
      note: kategori2Nama,
      createdBy: createdBy,
    ));

    return result;
  }

  /// Bangun transaksi transfer antar dompet.
  CuanTransaction _buatTransfer({
    required int year,
    required int month,
    required int tgl,
    required String fromWalletId,
    required String toWalletId,
    required int nominal,
    required String createdBy,
  }) {
    final transferId = 'transfer_${fromWalletId}_${toWalletId}_$tgl';
    return CuanTransaction(
      id: '${transferId}_out',
      walletId: fromWalletId,
      type: TxType.transfer,
      amount: nominal,
      categoryId: null,
      categoryName: null,
      date: DateTime(year, month, tgl),
      note: 'Transfer ke $toWalletId',
      createdBy: createdBy,
      direction: 'out',
      counterWalletId: toWalletId,
      transferId: transferId,
    );
  }

  /// Bangun transaksi untuk variasi bulan (bukan bulan berjalan).
  List<CuanTransaction> _buildVariationTransactions(
    int year,
    int month,
    DateTime now,
  ) {
    final monthDiff = (now.year - year) * 12 + (now.month - month);

    // 1 bulan lalu: defisit (pengeluaran > pemasukan)
    if (monthDiff == 1) {
      return [
        CuanTransaction(
          id: 'var1_income_1',
          walletId: 'w1',
          type: TxType.income,
          amount: 3000000,
          categoryId: 'c5',
          categoryName: 'Gaji',
          date: DateTime(year, month, 10),
          note: 'Gaji',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var1_expense_1',
          walletId: 'w1',
          type: TxType.expense,
          amount: 3000000,
          categoryId: 'c1',
          categoryName: 'Makanan & Minuman',
          date: DateTime(year, month, 5),
          note: 'Makanan & Minuman',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var1_expense_2',
          walletId: 'w2',
          type: TxType.expense,
          amount: 2000000,
          categoryId: 'c2',
          categoryName: 'Tagihan & Utilitas',
          date: DateTime(year, month, 15),
          note: 'Tagihan & Utilitas',
          createdBy: _createdBy,
        ),
      ];
    }

    // 2 bulan lalu: hanya satu kategori pengeluaran
    if (monthDiff == 2) {
      return [
        CuanTransaction(
          id: 'var2_income_1',
          walletId: 'w1',
          type: TxType.income,
          amount: 1000000,
          categoryId: 'c5',
          categoryName: 'Gaji',
          date: DateTime(year, month, 5),
          note: 'Gaji',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var2_expense_1',
          walletId: 'w1',
          type: TxType.expense,
          amount: 500000,
          categoryId: 'c1',
          categoryName: 'Makanan & Minuman',
          date: DateTime(year, month, 3),
          note: 'Makanan & Minuman',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var2_expense_2',
          walletId: 'w1',
          type: TxType.expense,
          amount: 400000,
          categoryId: 'c1',
          categoryName: 'Makanan & Minuman',
          date: DateTime(year, month, 20),
          note: 'Makanan & Minuman',
          createdBy: _createdBy,
        ),
      ];
    }

    // 3 bulan lalu: lebih dari 5 kategori pengeluaran
    if (monthDiff == 3) {
      return [
        CuanTransaction(
          id: 'var3_income_1',
          walletId: 'w1',
          type: TxType.income,
          amount: 2000000,
          categoryId: 'c5',
          categoryName: 'Gaji',
          date: DateTime(year, month, 1),
          note: 'Gaji',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var3_expense_1',
          walletId: 'w1',
          type: TxType.expense,
          amount: 300000,
          categoryId: 'c1',
          categoryName: 'Makanan & Minuman',
          date: DateTime(year, month, 2),
          note: 'Makanan & Minuman',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var3_expense_2',
          walletId: 'w2',
          type: TxType.expense,
          amount: 200000,
          categoryId: 'c2',
          categoryName: 'Tagihan & Utilitas',
          date: DateTime(year, month, 5),
          note: 'Tagihan & Utilitas',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var3_expense_3',
          walletId: 'w3',
          type: TxType.expense,
          amount: 150000,
          categoryId: 'c3',
          categoryName: 'Belanja & Lifestyle',
          date: DateTime(year, month, 8),
          note: 'Belanja & Lifestyle',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var3_expense_4',
          walletId: 'w1',
          type: TxType.expense,
          amount: 100000,
          categoryId: 'c4',
          categoryName: 'Transportasi',
          date: DateTime(year, month, 10),
          note: 'Transportasi',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var3_expense_5',
          walletId: 'w2',
          type: TxType.expense,
          amount: 250000,
          categoryId: 'c8',
          categoryName: 'Hiburan',
          date: DateTime(year, month, 12),
          note: 'Hiburan',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var3_expense_6',
          walletId: 'w3',
          type: TxType.expense,
          amount: 180000,
          categoryId: 'c9',
          categoryName: 'Kesehatan',
          date: DateTime(year, month, 15),
          note: 'Kesehatan',
          createdBy: _createdBy,
        ),
        CuanTransaction(
          id: 'var3_expense_7',
          walletId: 'w1',
          type: TxType.expense,
          amount: 220000,
          categoryId: 'c10',
          categoryName: 'Pendidikan',
          date: DateTime(year, month, 18),
          note: 'Pendidikan',
          createdBy: _createdBy,
        ),
      ];
    }

    // 4 bulan lalu dan lebih lama: kosong (4 bulan lalu ditangani di loadReport)
    return [];
  }
}
