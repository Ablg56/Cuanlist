// Helper format angka & tanggal untuk halaman Laporan.
// Tanpa paket intl; semua teks bahasa Indonesia.

/// Format "Rp 18.500.000" (pemisah ribuan titik).
/// Negatif "-Rp 1.200.000". Nol -> "Rp 0".
String formatRupiah(int n) {
  final negatif = n < 0;
  final teks = 'Rp ${_grupRibuan(n.abs())}';
  return negatif ? '-$teks' : teks;
}

/// Seperti [formatRupiah] tetapi diawali tanda.
/// Positif "+Rp 11.270.000", nol "Rp 0", negatif "-Rp ...".
String formatBersih(int n) {
  if (n > 0) return '+${formatRupiah(n)}';
  return formatRupiah(n); // nol -> "Rp 0", negatif -> "-Rp ..."
}

/// Label ringkas untuk grafik/kartu.
/// >= 1.000.000.000 -> "1,2 miliar"; >= 1.000.000 -> "4,2 jt";
/// >= 1.000 -> "925 rb"; di bawah itu "500".
/// Satu angka desimal dengan koma, ",0" dihapus ("5 jt", bukan "5,0 jt"),
/// pembulatan biasa.
/// Jika [tanda] true, positif diawali "+" (mis. "+4,2 jt") dan negatif "-".
/// Nol -> "0".
String formatSingkat(int n, {bool tanda = false}) {
  if (n == 0) return '0';

  final negatif = n < 0;
  final abs = n.abs();

  String inti;
  if (abs >= 1000000000) {
    inti = '${_satuDesimal(abs / 1000000000)} miliar';
  } else if (abs >= 1000000) {
    inti = '${_satuDesimal(abs / 1000000)} jt';
  } else if (abs >= 1000) {
    inti = '${_satuDesimal(abs / 1000)} rb';
  } else {
    inti = '$abs';
  }

  if (negatif) return '-$inti';
  if (tanda) return '+$inti';
  return inti;
}

/// Dibulatkan ke bilangan bulat, "40%".
String formatPersen(double nilai) {
  return '${nilai.round()}%';
}

/// "Januari" .. "Desember". [bulan] 1-12.
String namaBulan(int bulan) {
  assert(bulan >= 1 && bulan <= 12, 'Bulan harus 1-12, ditemukan $bulan');
  return _namaBulan[bulan - 1];
}

/// "Oktober 2026".
String namaBulanTahun(int tahun, int bulan) {
  return '${namaBulan(bulan)} $tahun';
}

const List<String> _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// "1.234.567.890" (tanpa awalan "Rp", tanpa tanda).
String _grupRibuan(int n) {
  final s = n.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
    buffer.write(s[i]);
  }
  return buffer.toString();
}

/// Satu angka desimal dengan koma, ",0" dihapus. [v] harus >= 0.
String _satuDesimal(double v) {
  final dibulatkan = (v * 10).round();
  final bulat = dibulatkan ~/ 10;
  final desimal = dibulatkan % 10;
  if (desimal == 0) return '$bulat';
  return '$bulat,$desimal';
}
