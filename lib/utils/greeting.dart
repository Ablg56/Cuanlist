// Fungsi murni untuk sapaan header dan konteks harian. Tanpa Flutter/Firebase.

/// Gunakan gaya formal (dengan awalan "Selamat") bila true.
const bool kFormalGreeting = false;

/// Sapaan waktu lokal berdasarkan [now.hour] (bukan UTC).
///
/// Rentang:
/// - 04.00-10.59: Pagi / Selamat pagi
/// - 11.00-14.59: Siang / Selamat siang
/// - 15.00-17.59: Sore / Selamat sore
/// - 18.00-03.59: Malam / Selamat malam
String timeGreeting(DateTime now, {bool formal = kFormalGreeting}) {
  final jam = now.hour;
  String kata;
  if (jam >= 4 && jam <= 10) {
    kata = formal ? 'Selamat pagi' : 'Pagi';
  } else if (jam >= 11 && jam <= 14) {
    kata = formal ? 'Selamat siang' : 'Siang';
  } else if (jam >= 15 && jam <= 17) {
    kata = formal ? 'Selamat sore' : 'Sore';
  } else {
    kata = formal ? 'Selamat malam' : 'Malam';
  }
  return kata;
}

/// Ambil kata pertama dari [fullName], dengan aturan:
/// - di-trim dan dipecah pada spasi (abaikan spasi ganda/tab);
/// - jika kata pertama berakhir titik atau hanya satu huruf DAN masih ada
///   kata berikutnya, lewati kata itu (mis. "M. Abil" -> "Abil");
/// - jika tidak ada kata, kembalikan string kosong.
String firstName(String fullName) {
  final kata = fullName.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  if (kata.isEmpty) return '';
  var idx = 0;
  final pertama = kata[0];
  if ((pertama.endsWith('.') || pertama.length == 1) && kata.length > 1) {
    idx = 1;
  }
  return kata[idx];
}

/// Daftar tip harian (tanpa digit, minimal 7 kalimat pendek).
final List<String> _tips = [
  'Catat pengeluaran kecil, lama-lama jadi bukit',
  'Pisahkan kebutuhan dan keinginan sebelum belanja',
  'Sisihkan tabungan di awal, bukan dari sisa',
  'Cek kantongmu sebelum checkout',
  'Bayar tagihan sebelum jatuh tempo agar tak kena denda',
  'Bandingkan harga sebelum membeli',
  'Satu catatan hari ini, satu langkah lebih terkontrol',
];

/// Hitung hari dalam setahun (1-366) tanpa paket intl.
int _dayOfYear(DateTime d) {
  final awalTahun = DateTime(d.year);
  return d.difference(awalTahun).inDays + 1;
}

/// Teks konteks harian tanpa angka atau nominal.
///
/// Prioritas dari atas:
/// - tanggal 1-3: "Awal bulan, saatnya atur anggaran"
/// - tanggal 25 ke atas: "Menjelang akhir bulan, tetap hemat ya"
/// - Sabtu atau Minggu: "Akhir pekan, jangan lupa catat jajanmu"
/// - selainnya: satu tip dari daftar const yang dipilih deterministik
///   dengan (hari dalam setahun) % panjang daftar.
String contextLine(DateTime now) {
  final tanggal = now.day;
  final hariIni = now.weekday;

  if (tanggal >= 1 && tanggal <= 3) {
    return 'Awal bulan, saatnya atur anggaran';
  }
  if (tanggal >= 25) {
    return 'Menjelang akhir bulan, tetap hemat ya';
  }
  if (hariIni == DateTime.saturday || hariIni == DateTime.sunday) {
    return 'Akhir pekan, jangan lupa catat jajanmu';
  }

  final indeks = _dayOfYear(now) % _tips.length;
  return _tips[indeks];
}
