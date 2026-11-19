import 'package:cuanlist/home/home_summary.dart';
import 'package:cuanlist/models.dart';
import 'package:flutter_test/flutter_test.dart';

Wallet _wallet({
  String id = 'w1',
  String name = 'Dompet',
  String type = WalletType.cash,
  int balance = 0,
  String? accountNumber,
}) {
  return Wallet(
    id: id,
    name: name,
    type: type,
    balance: balance,
    ownerId: 'u1',
    members: {'u1': Role.owner},
    memberIds: ['u1'],
    accountNumber: accountNumber,
  );
}

HistCuanTransaction _tx({
  String id = 't1',
  String walletId = 'w1',
  String type = TxType.expense,
  int amount = 1000,
  String? categoryName,
  String note = '',
  String? direction,
  DateTime? date,
  String? counterWalletId,
  String? transferId,
}) {
  return HistCuanTransaction(
    id: id,
    walletId: walletId,
    type: type,
    amount: amount,
    date: date ?? DateTime(2026, 11, 7, 9, 30),
    createdBy: 'u1',
    categoryName: categoryName ?? '',
    note: note,
    direction: direction,
    counterWalletId: counterWalletId,
    transferId: transferId,
    time: '09:30 WIB',
  );
}

void main() {
  group('totalSaldo', () {
    test('jumlah balance semua dompet', () {
      expect(
        totalSaldo([
          _wallet(id: 'w1', balance: 1000000),
          _wallet(id: 'w2', balance: 2500000),
          _wallet(id: 'w3', balance: 500000),
        ]),
        4000000,
      );
    });

    test('tanpa dompet = 0', () {
      expect(totalSaldo([]), 0);
    });
  });

  group('pemasukanBulanIni', () {
    test('hanya income dalam bulan ini, transfer diabaikan', () {
      final txs = [
        _tx(type: TxType.income, amount: 5000000, date: DateTime(2026, 11, 10)),
        _tx(type: TxType.expense, amount: 1000000, date: DateTime(2026, 11, 10)),
        _tx(
          type: TxType.transfer,
          amount: 2000000,
          date: DateTime(2026, 11, 10),
          direction: 'in',
        ),
        _tx(
          type: TxType.income,
          amount: 3000000,
          date: DateTime(2026, 10, 10),
        ), // bulan lalu
      ];
      expect(pemasukanBulanIni(txs, 2026, 11), 5000000);
    });

    test('batas bulan: tanggal 1 00.00 masuk, hari lalu 23.59 keluar', () {
      final txs = [
        _tx(
          type: TxType.income,
          amount: 1000000,
          date: DateTime(2026, 11, 1, 0, 0),
        ),
        _tx(
          type: TxType.income,
          amount: 2000000,
          date: DateTime(2026, 10, 31, 23, 59),
        ),
      ];
      expect(pemasukanBulanIni(txs, 2026, 11), 1000000);
    });

    test('batas bulan: hari terakhir 23.59 masuk, tanggal 1 bulan depan keluar', () {
      final txs = [
        _tx(
          type: TxType.income,
          amount: 1000000,
          date: DateTime(2026, 11, 30, 23, 59),
        ),
        _tx(
          type: TxType.income,
          amount: 2000000,
          date: DateTime(2026, 12, 1, 0, 0),
        ),
      ];
      expect(pemasukanBulanIni(txs, 2026, 11), 1000000);
    });

    test('tanpa transaksi = 0', () {
      expect(pemasukanBulanIni([], 2026, 11), 0);
    });
  });

  group('pengeluaranBulanIni', () {
    test('hanya expense dalam bulan ini, transfer diabaikan', () {
      final txs = [
        _tx(type: TxType.expense, amount: 2000000, date: DateTime(2026, 11, 10)),
        _tx(type: TxType.income, amount: 5000000, date: DateTime(2026, 11, 10)),
        _tx(
          type: TxType.transfer,
          amount: 1000000,
          date: DateTime(2026, 11, 10),
          direction: 'out',
        ),
      ];
      expect(pengeluaranBulanIni(txs, 2026, 11), 2000000);
    });

    test('tanpa transaksi = 0', () {
      expect(pengeluaranBulanIni([], 2026, 11), 0);
    });
  });

  group('jumlahTransaksiKeluarBulanIni', () {
    test('hitung expense, abaikan transfer out', () {
      final txs = [
        _tx(type: TxType.expense, amount: 1000000, date: DateTime(2026, 11, 10)),
        _tx(type: TxType.expense, amount: 2000000, date: DateTime(2026, 11, 11)),
        _tx(
          type: TxType.transfer,
          amount: 500000,
          date: DateTime(2026, 11, 12),
          direction: 'out',
        ),
      ];
      expect(jumlahTransaksiKeluarBulanIni(txs, 2026, 11), 2);
    });

    test('tanpa transaksi = 0', () {
      expect(jumlahTransaksiKeluarBulanIni([], 2026, 11), 0);
    });
  });

  group('jumlahKategoriPemasukanBedaBulanIni', () {
    test('kategori unik, nama kosong sebagai Tanpa kategori', () {
      final txs = [
        _tx(
          type: TxType.income,
          categoryName: 'Gaji',
          date: DateTime(2026, 11, 10),
        ),
        _tx(
          type: TxType.income,
          categoryName: 'Gaji',
          date: DateTime(2026, 11, 11),
        ),
        _tx(
          type: TxType.income,
          categoryName: 'Uang saku',
          date: DateTime(2026, 11, 12),
        ),
        _tx(
          type: TxType.income,
          categoryName: '',
          date: DateTime(2026, 11, 13),
        ),
        _tx(
          type: TxType.expense,
          categoryName: 'Gaji',
          date: DateTime(2026, 11, 10),
        ), // bukan income
      ];
      expect(jumlahKategoriPemasukanBedaBulanIni(txs, 2026, 11), 3);
    });

    test('kategori kembar berbeda huruf besar-kecil dihitung sebagai dua', () {
      final txs = [
        _tx(
          type: TxType.income,
          categoryName: 'Makanan',
          date: DateTime(2026, 11, 10),
        ),
        _tx(
          type: TxType.income,
          categoryName: 'makanan',
          date: DateTime(2026, 11, 11),
        ),
      ];
      expect(jumlahKategoriPemasukanBedaBulanIni(txs, 2026, 11), 2);
    });

    test('tanpa transaksi = 0', () {
      expect(jumlahKategoriPemasukanBedaBulanIni([], 2026, 11), 0);
    });
  });

  group('netCashflowBulanIni', () {
    test('pemasukan - pengeluaran', () {
      final txs = [
        _tx(type: TxType.income, amount: 5000000, date: DateTime(2026, 11, 10)),
        _tx(type: TxType.expense, amount: 2000000, date: DateTime(2026, 11, 11)),
      ];
      expect(netCashflowBulanIni(txs, 2026, 11), 3000000);
    });

    test('tanpa transaksi = 0', () {
      expect(netCashflowBulanIni([], 2026, 11), 0);
    });
  });

  group('persentasePertumbuhan', () {
    test('net / (totalSaldo - net) * 100 satu desimal', () {
      expect(persentasePertumbuhan(10000000, 2000000), 25.0);
      expect(persentasePertumbuhan(10000000, -1000000), closeTo(-9.09, 0.01));
    });

    test('null bila saldo awal <= 0', () {
      expect(persentasePertumbuhan(0, 1000000), isNull);
      expect(persentasePertumbuhan(-500000, 1000000), isNull);
    });
  });

  group('labelStatus', () {
    test('tanpa transaksi bulan ini', () {
      expect(
        labelStatus(
          pemasukan: 0,
          pengeluaran: 0,
          net: 0,
          adaTransaksi: false,
        ),
        'Belum ada transaksi bulan ini',
      );
    });

    test('net negatif = defisit', () {
      expect(
        labelStatus(
          pemasukan: 1000000,
          pengeluaran: 2000000,
          net: -1000000,
          adaTransaksi: true,
        ),
        'Arus kas defisit',
      );
    });

    test('net >= 20% pemasukan = sehat', () {
      expect(
        labelStatus(
          pemasukan: 10000000,
          pengeluaran: 7000000,
          net: 3000000,
          adaTransaksi: true,
        ),
        'Arus kas sehat',
      );
    });

    test('net < 20% pemasukan = stabil', () {
      expect(
        labelStatus(
          pemasukan: 10000000,
          pengeluaran: 9000000,
          net: 1000000,
          adaTransaksi: true,
        ),
        'Arus kas stabil',
      );
    });
  });

  group('transaksiTerbaru', () {
    test('maksimal 5, urut terbaru dulu, termasuk transfer', () {
      final txs = [
        _tx(id: 't1', date: DateTime(2026, 11, 1)),
        _tx(id: 't2', date: DateTime(2026, 11, 5)),
        _tx(id: 't3', date: DateTime(2026, 11, 3)),
        _tx(id: 't4', date: DateTime(2026, 11, 10)),
        _tx(id: 't5', date: DateTime(2026, 11, 2)),
        _tx(id: 't6', date: DateTime(2026, 11, 8)),
      ];
      final result = transaksiTerbaru(txs);
      expect(result.length, 5);
      expect(result.map((t) => t.id), ['t4', 't6', 't2', 't3', 't5']);
    });

    test('termasuk transfer', () {
      final txs = [
        _tx(
          id: 'tr1',
          type: TxType.transfer,
          direction: 'out',
          date: DateTime(2026, 11, 10),
        ),
        _tx(id: 't1', date: DateTime(2026, 11, 1)),
      ];
      final result = transaksiTerbaru(txs);
      expect(result.length, 2);
      expect(result.map((t) => t.id), ['tr1', 't1']);
    });

    test('tanpa transaksi = kosong', () {
      expect(transaksiTerbaru([]), isEmpty);
    });
  });

  group('teksKartuKantong', () {
    test('cash = Tunai', () {
      expect(teksKartuKantong(_wallet(type: WalletType.cash)), 'Tunai');
    });

    test('bank = Bank', () {
      expect(teksKartuKantong(_wallet(type: WalletType.bank)), 'Bank');
    });

    test('ewallet = E-wallet', () {
      expect(teksKartuKantong(_wallet(type: WalletType.ewallet)), 'E-wallet');
    });

    test('bank dengan accountNumber tambah 4 digit terakhir', () {
      expect(
        teksKartuKantong(
          _wallet(type: WalletType.bank, accountNumber: '1234567890'),
        ),
        'Bank • 7890',
      );
    });

    test('accountNumber kurang dari 4 digit tampil apa adanya', () {
      expect(
        teksKartuKantong(
          _wallet(type: WalletType.bank, accountNumber: '12'),
        ),
        'Bank • 12',
      );
    });

    test('tanpa accountNumber hanya jenis', () {
      expect(teksKartuKantong(_wallet(type: WalletType.cash)), 'Tunai');
    });
  });

  group('formatTanggalBeranda', () {
    final now = DateTime(2026, 11, 12, 10, 0);

    test('hari ini dengan jam bukan 00:00', () {
      expect(
        formatTanggalBeranda(DateTime(2026, 11, 12, 9, 30), now),
        'Hari ini 09:30',
      );
    });

    test('hari ini tepat 00:00 hanya Hari ini', () {
      expect(
        formatTanggalBeranda(DateTime(2026, 11, 12, 0, 0), now),
        'Hari ini',
      );
    });

    test('kemarin', () {
      expect(
        formatTanggalBeranda(DateTime(2026, 11, 11, 8, 0), now),
        'Kemarin',
      );
    });

    test('bulan lain tahun sama', () {
      expect(
        formatTanggalBeranda(DateTime(2026, 10, 24, 0, 0), now),
        '24 Okt',
      );
    });

    test('beda tahun tambah tahun', () {
      expect(
        formatTanggalBeranda(DateTime(2025, 12, 31, 0, 0), now),
        '31 Des 2025',
      );
    });
  });

  group('formatNominalTransaksi', () {
    test('income -> +Rp', () {
      expect(formatNominalTransaksi(TxType.income, 5000000), '+Rp 5.000.000');
    });

    test('expense -> -Rp', () {
      expect(formatNominalTransaksi(TxType.expense, 250000), '-Rp 250.000');
    });

    test('transfer -> tanpa tanda', () {
      expect(formatNominalTransaksi(TxType.transfer, 5000000), 'Rp 5.000.000');
    });

    test('angka 0', () {
      expect(formatNominalTransaksi(TxType.income, 0), '+Rp 0');
      expect(formatNominalTransaksi(TxType.expense, 0), '-Rp 0');
      expect(formatNominalTransaksi(TxType.transfer, 0), 'Rp 0');
    });

    test('angka 999', () {
      expect(formatNominalTransaksi(TxType.income, 999), '+Rp 999');
      expect(formatNominalTransaksi(TxType.expense, 999), '-Rp 999');
      expect(formatNominalTransaksi(TxType.transfer, 999), 'Rp 999');
    });

    test('angka 1.250.000.000', () {
      expect(
        formatNominalTransaksi(TxType.income, 1250000000),
        '+Rp 1.250.000.000',
      );
      expect(
        formatNominalTransaksi(TxType.expense, 1250000000),
        '-Rp 1.250.000.000',
      );
      expect(
        formatNominalTransaksi(TxType.transfer, 1250000000),
        'Rp 1.250.000.000',
      );
    });
  });
}
