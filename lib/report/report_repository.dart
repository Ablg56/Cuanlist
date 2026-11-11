import '../models.dart';

/// Antarmuka lapisan data laporan arus kas.
abstract class ReportRepository {
  /// Muat semua dompet yang tersedia.
  Future<List<Wallet>> loadWallets();

  /// Muat semua kategori yang tersedia.
  Future<List<CuanCategory>> loadCategories();

  /// Muat laporan arus kas untuk [walletIds] dalam rentang bulan [year]/[month].
  /// Jika [categoryIds] tidak kosong, hanya transaksi dengan kategori yang
  /// termasuk dalam set yang dimuat.
  Future<CashflowReport> loadReport({
    required List<String> walletIds,
    required int year,
    required int month,
    Set<String> categoryIds = const {},
  });
}

/// Gagal memuat laporan dari backend Firebase. [message] sudah dalam bahasa
/// Indonesia dan siap ditampilkan di [ErrorState].
class ReportFailure implements Exception {
  const ReportFailure(this.message);
  final String message;

  @override
  String toString() => 'ReportFailure: $message';
}
