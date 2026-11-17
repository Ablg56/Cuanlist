import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../palete/color_palet.dart';

// TODO: ganti dengan kontak resmi Cuanlist.
const _kontakWhatsApp = '+62 812-0000-0000';
const _kontakEmail = 'bantuan@cuanlist.id';

class _Kategori {
  const _Kategori(this.nama, this.deskripsi, this.ikon);
  final String nama;
  final String deskripsi;
  final IconData ikon;
}

class _Faq {
  const _Faq(this.kategori, this.tanya, this.jawab);
  final String kategori;
  final String tanya;
  final String jawab;
}

const _daftarKategori = [
  _Kategori('Akun & Keamanan', 'Reset PIN, biometrik, autentikasi 2FA data',
      Icons.gpp_good_outlined),
  _Kategori('Transaksi & Bank', 'Koneksi BCA, Mandiri & integrasi e-wallet',
      Icons.account_balance_outlined),
  _Kategori('Laporan & Budget', 'Analisis cashflow & batas bujet bulanan',
      Icons.bar_chart_rounded),
  _Kategori('Cuanlist Pro', 'Faktur langganan, metode tagihan & benefit',
      Icons.workspace_premium_outlined),
];

// TODO: sesuaikan jawaban dengan fitur yang benar-benar ada di aplikasi.
const _daftarFaq = [
  _Faq(
    'Transaksi & Bank',
    'Bagaimana cara menyambungkan rekening bank otomatis?',
    'Buka Akun > Akun & Rekening > Tambah Rekening / Dompet Baru, pilih tipe '
        'Bank, lalu isi nama rekening dan saldo awal. Setelah itu rekening '
        'bisa dipilih sebagai sumber dana saat mencatat transaksi.',
  ),
  _Faq(
    'Akun & Keamanan',
    'Apakah data keuangan dan riwayat transaksi saya aman di Cuanlist?',
    'Data tersimpan di akun Anda dan hanya bisa diakses setelah login. '
        'Dompet bersama hanya dapat dilihat oleh anggota yang Anda undang.',
  ),
  _Faq(
    'Laporan & Budget',
    'Bagaimana cara mengunduh laporan bulanan format PDF/Excel?',
    'Buka menu Laporan, pilih periode yang diinginkan, lalu ketuk tombol '
        'unduh. Berkas laporan dapat dibuka di aplikasi spreadsheet.',
  ),
  _Faq(
    'Transaksi & Bank',
    'Kenapa transaksi otomatis belum muncul di dashboard?',
    'Pastikan perangkat terhubung ke internet, lalu periksa filter tanggal '
        'dan dompet di halaman Transaksi. Tarik layar ke bawah untuk memuat '
        'ulang data.',
  ),
  _Faq(
    'Laporan & Budget',
    'Bagaimana cara mengubah batas anggaran bulanan?',
    'Buka menu Laporan, pilih kategori yang ingin diatur, lalu ubah nominal '
        'batas bulanannya dan simpan.',
  ),
];

BoxDecoration _kartu() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFE6E8F0)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    );

class PusatBantuan extends StatefulWidget {
  const PusatBantuan({super.key});

  @override
  State<PusatBantuan> createState() => _PusatBantuanState();
}

class _PusatBantuanState extends State<PusatBantuan> {
  static const _hijau = Color(0xFF007A53);
  static const _judul = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: ColorsPalet.primaryNavy,
  );

  final _cariC = TextEditingController();
  String? _aktif; // kategori yang sedang difilter

  @override
  void dispose() {
    _cariC.dispose();
    super.dispose();
  }

  List<_Faq> get _hasil {
    final q = _cariC.text.trim().toLowerCase();
    return _daftarFaq.where((f) {
      final cocokKategori = _aktif == null || f.kategori == _aktif;
      final cocokCari = q.isEmpty ||
          f.tanya.toLowerCase().contains(q) ||
          f.jawab.toLowerCase().contains(q);
      return cocokKategori && cocokCari;
    }).toList();
  }

  void _salin(String label, String nilai) {
    Clipboard.setData(ClipboardData(text: nilai));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label disalin: $nilai')));
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasil;
    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      // App bar gaya halaman sub-profil (sama seperti Akun & Rekening)
      appBar: AppBar(
        backgroundColor: ColorsPalet.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: ColorsPalet.primaryNavy),
        title: const Text(
          'Pusat Bantuan & FAQ',
          style: TextStyle(
            color: ColorsPalet.primaryNavy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _kolomCari(),
              const SizedBox(height: 24),
              const Text('Kategori Bantuan', style: _judul),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _daftarKategori.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 158,
                ),
                itemBuilder: (_, i) => _tileKategori(_daftarKategori[i]),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Text('Pertanyaan Populer', style: _judul),
                  const SizedBox(width: 6),
                  const Icon(Icons.verified, size: 18, color: _hijau),
                  const Spacer(),
                  Text(
                    '${hasil.length} Pertanyaan',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ColorsPalet.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (hasil.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: _kartu(),
                  child: const Text(
                    'Tidak ada pertanyaan yang cocok. Coba kata kunci atau kategori lain.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: ColorsPalet.textSecondary),
                  ),
                )
              else
                for (final f in hasil) _faqTile(f),
              const SizedBox(height: 14),
              _kartuBantuan(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kolomCari() => TextField(
        controller: _cariC,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Cari topik bantuan, kata kunci, masalah...',
          hintStyle: const TextStyle(color: Color(0xFF8A94A6), fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: ColorsPalet.textSecondary),
          suffixIcon: _cariC.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () {
                    _cariC.clear();
                    setState(() {});
                  },
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE6E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: ColorsPalet.primaryTeal, width: 1.4),
          ),
        ),
      );

  Widget _tileKategori(_Kategori k) {
    final on = _aktif == k.nama;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => _aktif = on ? null : k.nama),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: on ? const Color(0xFFEAF7F1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: on ? _hijau : const Color(0xFFE6E8F0),
            width: on ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: ColorsPalet.bgIconProfilBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(k.ikon, size: 22, color: ColorsPalet.iconProfilBlue),
            ),
            const SizedBox(height: 14),
            Text(
              k.nama,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ColorsPalet.primaryNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              k.deskripsi,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: ColorsPalet.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _faqTile(_Faq f) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: _kartu(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: PageStorageKey(f.tanya),
              shape: const Border(),
              collapsedShape: const Border(),
              iconColor: ColorsPalet.primaryNavy,
              collapsedIconColor: ColorsPalet.primaryNavy,
              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              childrenPadding: const EdgeInsets.fromLTRB(33, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              title: Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: _hijau,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      f.tanya,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: ColorsPalet.primaryNavy,
                      ),
                    ),
                  ),
                ],
              ),
              children: [
                Text(
                  f.jawab,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: ColorsPalet.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _kartuBantuan() => GlassCard(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        glowAlignment: Alignment.bottomRight,
        glowAlpha: 0.25,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ColorsPalet.labelBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Bantuan Cepat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.support_agent,
                      color: ColorsPalet.mintGreen, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Masih butuh bantuan?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tim kami siap membantu apapun kendala Anda pada aplikasi Cuanlist kami.',
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _salin('Nomor WhatsApp', _kontakWhatsApp),
                    style: FilledButton.styleFrom(
                      backgroundColor: ColorsPalet.labelBg,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.chat_outlined, size: 20),
                    label: const Text('WhatsApp',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _salin('Email', _kontakEmail),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.mail_outline, size: 20),
                    label: const Text('Email Kami',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}