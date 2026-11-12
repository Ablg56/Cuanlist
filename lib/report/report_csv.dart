// Pembuat CSV laporan (murni, tanpa Flutter/Firestore).
import '../models.dart';

/// Pemisah kolom CSV.
const String csvSeparator = ';';

const String _crlf = '\r\n';

const List<String> _header = [
  'Tanggal',
  'Dompet',
  'Jenis',
  'Kategori',
  'Nominal',
  'Keterangan',
];

/// Bangun teks CSV laporan dari [txs].
///
/// - String dimulai dengan kata "Tanggal" (tanpa BOM). BOM ditambahkan saat
///   berkas diubah menjadi byte oleh `csvToBytes` di `csv_saver.dart`.
/// - Pemisah kolom [csvSeparator], akhir baris `\r\n`.
/// - Urut dari transaksi terlama ke terbaru.
/// - [walletNames] memetakan id dompet ke nama; id tak dikenal memakai id.
String buildReportCsv(
  List<CuanTransaction> txs,
  Map<String, String> walletNames,
) {
  final rows = List<CuanTransaction>.of(txs)
    ..sort((a, b) => a.date.compareTo(b.date));

  final buffer = StringBuffer();
  buffer.write(_header.map(_escape).join(csvSeparator));
  buffer.write(_crlf);

  for (final tx in rows) {
    final fields = <String>[
      _formatDate(tx.date),
      walletNames[tx.walletId] ?? tx.walletId,
      tx.type == TxType.income ? 'Pemasukan' : 'Pengeluaran',
      tx.categoryName ?? '',
      tx.signedAmount.toString(),
      tx.note,
    ];
    buffer.write(fields.map(_escape).join(csvSeparator));
    buffer.write(_crlf);
  }

  return buffer.toString();
}

String _formatDate(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

/// Bungkus [value] dengan tanda kutip bila mengandung pemisah, kutip,
/// koma, atau baris baru. Kutip di dalam nilai digandakan.
String _escape(String value) {
  final perluKutip =
      value.contains(csvSeparator) ||
      value.contains('"') ||
      value.contains(',') ||
      value.contains('\n') ||
      value.contains('\r');
  if (!perluKutip) return value;
  return '"${value.replaceAll('"', '""')}"';
}
