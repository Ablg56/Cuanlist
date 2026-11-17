// Data gabungan untuk halaman Beranda.
import 'package:cuanlist/models.dart';

/// Hasil gabungan dompet dan histori transaksi untuk Beranda.
class HomeData {
  final List<Wallet> wallets;
  final List<HistCuanTransaction> transactions;

  const HomeData({
    required this.wallets,
    required this.transactions,
  });

  /// Apakah tidak ada dompet dan transaksi sama sekali.
  bool get isEmpty => wallets.isEmpty && transactions.isEmpty;

  /// Jumlah dompet yang tersedia.
  int get walletCount => wallets.length;

  /// Total saldo semua dompet.
  int get totalSaldo => wallets.fold<int>(0, (sum, w) => sum + w.balance);
}
