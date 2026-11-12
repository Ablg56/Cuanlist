// Simpan CSV ke berkas lewat dialog penyimpanan sistem.
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

/// Hasil upaya menyimpan CSV.
enum CsvSaveResult {
  /// Berkas berhasil disimpan.
  saved,

  /// Pengguna membatalkan dialog (bukan error).
  cancelled,

  /// Terjadi kesalahan saat menyimpan.
  failed,
}

/// Apakah berkas CSV diawali BOM UTF-8. Ubah ke `false` bila tidak diinginkan.
const bool csvIncludeBom = true;

/// Byte BOM UTF-8 (U+FEFF).
const List<int> _utf8Bom = [0xEF, 0xBB, 0xBF];

/// Ubah teks [csv] menjadi byte UTF-8, dengan BOM di depan bila [bom] true.
///
/// Fungsi murni: tidak menyentuh berkas maupun platform.
List<int> csvToBytes(String csv, {bool bom = csvIncludeBom}) {
  final data = utf8.encode(csv);
  if (!bom) return data;
  return <int>[..._utf8Bom, ...data];
}

/// Minta pengguna memilih lokasi dan simpan [csv] sebagai [fileName].
///
/// [csv] tidak berisi BOM; BOM ditambahkan di sini sebagai byte.
Future<CsvSaveResult> saveCsv(String csv, String fileName) async {
  try {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: Uint8List.fromList(csvToBytes(csv, bom: csvIncludeBom)),
      mimeType: 'text/csv',
    );
    return uri == null ? CsvSaveResult.cancelled : CsvSaveResult.saved;
  } catch (e) {
    debugPrint('Gagal menyimpan CSV: $e');
    return CsvSaveResult.failed;
  }
}
