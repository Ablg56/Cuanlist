// Filter laporan: pilihan ganda dompet dan kategori.
// Set kosong berarti "Semua" (tidak difilter).
// Murni, tanpa Flutter.
import '../models.dart';

/// Filter laporan dengan pilihan ganda [walletIds] dan [categoryIds].
/// Set kosong berarti "Semua".
class ReportFilter {
  const ReportFilter({
    this.walletIds = const {},
    this.categoryIds = const {},
  });

  /// Filter kosong (semua dompet, semua kategori).
  const ReportFilter.none() : this();

  final Set<String> walletIds;
  final Set<String> categoryIds;

  /// Apakah filter sedang aktif (salah satu set tidak kosong).
  bool get isActive => walletIds.isNotEmpty || categoryIds.isNotEmpty;

  /// Salin dengan set yang dapat diganti.
  ReportFilter copyWith({
    Object? walletIds = _kSama,
    Object? categoryIds = _kSama,
  }) {
    return ReportFilter(
      walletIds: walletIds == _kSama
          ? this.walletIds
          : Set<String>.from(walletIds as Iterable<String>),
      categoryIds: categoryIds == _kSama
          ? this.categoryIds
          : Set<String>.from(categoryIds as Iterable<String>),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReportFilter &&
        _setEquals(other.walletIds, walletIds) &&
        _setEquals(other.categoryIds, categoryIds);
  }

  @override
  int get hashCode {
    final walletList = walletIds.toList()..sort();
    final catList = categoryIds.toList()..sort();
    final walletHash = walletList.isEmpty ? 0 : Object.hashAll(walletList);
    final catHash = catList.isEmpty ? 0 : Object.hashAll(catList);
    return Object.hash(walletHash, catHash);
  }

  @override
  String toString() {
    return 'ReportFilter(walletIds: $walletIds, categoryIds: $categoryIds)';
  }
}

/// Sentinel konstan untuk "tidak diubah" di [ReportFilter.copyWith].
class _Sama {
  const _Sama();
}
const _Sama _kSama = _Sama();

/// Alihkan [id] dalam [current]. Hasilnya:
/// - kosong atau semua ID terpilih -> set kosong ("Semua"),
/// - selainnya -> set hasil toggle.
Set<String> toggleSelection(
  Set<String> current,
  String id,
  List<String> allIds,
) {
  final next = Set<String>.from(current);
  if (next.contains(id)) {
    next.remove(id);
  } else {
    next.add(id);
  }
  if (next.isEmpty || next.length == allIds.length) {
    return <String>{};
  }
  return next;
}

/// Kembalikan set kosong mewakili "Semua" (semua item terpilih).
Set<String> selectAll(List<String> allIds) => <String>{};

/// Daftar id dompet yang akan digunakan untuk memuat laporan berdasarkan filter.
/// - walletIds kosong -> semua id dompet.
/// - walletIds ada -> irisan dengan dompet yang masih ada di [wallets].
/// - irisan kosong (dompet sudah hilang) -> semua id dompet.
List<String> walletIdsFor(ReportFilter f, List<Wallet> wallets) {
  if (f.walletIds.isEmpty) {
    return wallets.map((w) => w.id).toList();
  }
  final available = wallets.map((w) => w.id).toSet();
  final irisan = f.walletIds.where(available.contains).toList();
  if (irisan.isEmpty) {
    return wallets.map((w) => w.id).toList();
  }
  return irisan;
}

bool _setEquals(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);
