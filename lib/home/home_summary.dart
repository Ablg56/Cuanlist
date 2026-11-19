// Perhitungan murni untuk halaman Beranda. Tanpa dependensi Flutter/Firebase.
import '../models.dart';
import '../views/laporan_widgets/currency_formatter.dart';

/// Total saldo semua dompet yang dapat diakses.
int totalSaldo(List<Wallet> wallets) {
  return wallets.fold<int>(0, (sum, w) => sum + w.balance);
}

/// Pemasukan bulan [year]/[month] (transfer tidak dihitung).
/// Batas bulan: tanggal 1 00.00 sampai tanggal 1 bulan berikutnya (waktu lokal).
int pemasukanBulanIni(
  List<HistCuanTransaction> txs,
  int year,
  int month,
) {
  final start = DateTime(year, month, 1);
  final end = DateTime(year, month + 1, 1);
  return txs
      .where((t) => !t.isTransfer)
      .where((t) => t.type == TxType.income)
      .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
      .fold<int>(0, (sum, t) => sum + t.amount);
}

/// Pengeluaran bulan [year]/[month] (transfer tidak dihitung).
int pengeluaranBulanIni(
  List<HistCuanTransaction> txs,
  int year,
  int month,
) {
  final start = DateTime(year, month, 1);
  final end = DateTime(year, month + 1, 1);
  return txs
      .where((t) => !t.isTransfer)
      .where((t) => t.type == TxType.expense)
      .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
      .fold<int>(0, (sum, t) => sum + t.amount);
}

/// Jumlah transaksi pengeluaran bulan [year]/[month] (transfer tidak dihitung).
int jumlahTransaksiKeluarBulanIni(
  List<HistCuanTransaction> txs,
  int year,
  int month,
) {
  final start = DateTime(year, month, 1);
  final end = DateTime(year, month + 1, 1);
  return txs
      .where((t) => !t.isTransfer)
      .where((t) => t.type == TxType.expense)
      .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
      .length;
}

/// Jumlah kategori pemasukan yang berbeda bulan [year]/[month].
/// Nama kategori kosong dihitung sebagai satu kelompok "Tanpa kategori".
int jumlahKategoriPemasukanBedaBulanIni(
  List<HistCuanTransaction> txs,
  int year,
  int month,
) {
  final start = DateTime(year, month, 1);
  final end = DateTime(year, month + 1, 1);
  final kategori = <String>{};
  for (final t in txs) {
    if (t.isTransfer || t.type != TxType.income) continue;
    if (!t.date.isBefore(start) && t.date.isBefore(end)) {
      final nama = t.categoryName;
      kategori.add(
        nama.trim().isEmpty ? 'Tanpa kategori' : nama,
      );
    }
  }
  return kategori.length;
}

/// Net cashflow bulan [year]/[month] = pemasukan - pengeluaran.
int netCashflowBulanIni(
  List<HistCuanTransaction> txs,
  int year,
  int month,
) {
  return pemasukanBulanIni(txs, year, month) -
      pengeluaranBulanIni(txs, year, month);
}

/// Persentase pertumbuhan = net / (totalSaldoAwal - net) * 100.
/// Mengembalikan null bila totalSaldoAwal <= 0.
double? persentasePertumbuhan(int totalSaldoAwal, int net) {
  if (totalSaldoAwal <= 0) return null;
  final awal = totalSaldoAwal - net;
  if (awal == 0) return null;
  return net / awal * 100;
}

/// Label status arus kas bulan ini.
String labelStatus({
  required int pemasukan,
  required int pengeluaran,
  required int net,
  required bool adaTransaksi,
}) {
  if (!adaTransaksi) return 'Belum ada transaksi bulan ini';
  if (net < 0) return 'Arus kas defisit';
  if (pemasukan > 0 && net >= pemasukan * 0.2) return 'Arus kas sehat';
  return 'Arus kas stabil';
}

/// Transaksi terbaru (maksimal [limit], termasuk transfer), urut terbaru dulu.
List<HistCuanTransaction> transaksiTerbaru(
  List<HistCuanTransaction> txs, {
  int limit = 5,
}) {
  final sorted = List<HistCuanTransaction>.from(txs)
    ..sort((a, b) => b.date.compareTo(a.date));
  return sorted.take(limit).toList();
}

/// Teks kecil kartu kantong: jenis dompet + 4 digit terakhir accountNumber bila ada.
String teksKartuKantong(Wallet wallet) {
  final jenis = switch (wallet.type) {
    WalletType.cash => 'Tunai',
    WalletType.bank => 'Bank',
    WalletType.ewallet => 'E-wallet',
    _ => wallet.type,
  };
  final rekening = wallet.accountNumber;
  if (rekening != null && rekening.isNotEmpty) {
    final last4 = rekening.length >= 4
        ? rekening.substring(rekening.length - 4)
        : rekening;
    return '$jenis • $last4';
  }
  return jenis;
}

/// Format nominal untuk daftar transaksi Beranda.
///
/// - income: "+Rp 5.000.000"
/// - expense: "-Rp 250.000"
/// - transfer: "Rp 5.000.000" (tanpa tanda)
String formatNominalTransaksi(String type, int amount) {
  final formatted = formatRupiah(amount);
  switch (type) {
    case TxType.income:
      return '+$formatted';
    case TxType.expense:
      return '-$formatted';
    default:
      return formatted;
  }
}
///
/// - Hari ini: "Hari ini HH:mm" (jam hanya bila bukan tepat 00:00),
///   jika tepat 00:00 maka hanya "Hari ini".
/// - Kemarin: "Kemarin".
/// - Lainnya: "dd Mmm" (+ " yyyy" bila beda tahun).
String formatTanggalBeranda(DateTime tx, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final txDate = DateTime(tx.year, tx.month, tx.day);

  if (txDate == today) {
    if (tx.hour == 0 && tx.minute == 0) return 'Hari ini';
    final hh = tx.hour.toString().padLeft(2, '0');
    final mm = tx.minute.toString().padLeft(2, '0');
    return 'Hari ini $hh:$mm';
  }
  if (txDate == yesterday) return 'Kemarin';

  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final teks = '${tx.day} ${bulan[tx.month - 1]}';
  if (tx.year != now.year) return '$teks ${tx.year}';
  return teks;
}
