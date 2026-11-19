import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../palete/color_palet.dart';

// TODO: ganti dengan data asli.
const _versi = 'v2.4.1 (Build 1084) • Okt 2026';
const _linkKomunitas = 'https://t.me/cuanlist';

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

class TentangCuanlist extends StatelessWidget {
  const TentangCuanlist({super.key});

  static const _hijau = Color(0xFF007A53);
  static const _judul = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: ColorsPalet.primaryNavy,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      // App bar gaya halaman sub-profil (sama seperti Akun & Rekening)
      appBar: AppBar(
        backgroundColor: ColorsPalet.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: ColorsPalet.primaryNavy),
        title: const Text(
          'Tentang Cuanlist',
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
              _hero(),
              const SizedBox(height: 16),
              _misi(),
              const SizedBox(height: 24),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Text('Pilar Nilai Cuanlist', style: _judul),
                  ),
                  // Text(
                  //   'Fondasi Kami',
                  //   style: TextStyle(
                  //     fontSize: 12,
                  //     fontWeight: FontWeight.w700,
                  //     color: ColorsPalet.textSecondary,
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 12),
              const _Pilar(
                ikon: Icons.gpp_good_outlined,
                bg: ColorsPalet.bgIconProfilGreen,
                warna: ColorsPalet.iconProfilGreen,
                judul: 'Keamanan Tingkat Bank',
                badge: '256-BIT',
                isi:
                    'Enkripsi data berlapis end-to-end, memastikan saldo dan '
                    'riwayat finansialmu tetap privat dan terlindungi 24/7.',
              ),
              const _Pilar(
                ikon: Icons.psychology_alt_outlined,
                bg: ColorsPalet.bgIconProfilBlue,
                warna: ColorsPalet.iconProfilBlue,
                judul: 'Automasi Cerdas',
                isi:
                    'Pelacakan arus kas cerdas secara real-time dan '
                    'kategorisasi instan tanpa beban pencatatan manual yang '
                    'membosankan.',
              ),
              const _Pilar(
                ikon: Icons.visibility_outlined,
                bg: ColorsPalet.bgIconProfilBlue,
                warna: ColorsPalet.iconProfilBlue,
                judul: 'Transparansi Penuh',
                isi:
                    'Nol komisi tersembunyi. Privasi finansial pengguna '
                    'adalah prioritas mutlak yang tidak pernah kami '
                    'kompromikan.',
              ),
              const SizedBox(height: 4),
              _dampak(),
              const SizedBox(height: 16),
              _perusahaan(),
              const SizedBox(height: 16),
              _komunitas(context),
              const SizedBox(height: 28),
              const Center(
                child: Text(
                  'Hak Cipta © 2026 PT Cuanlist Finansial Nusantara.\n'
                  'Hak cipta dilindungi undang-undang.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: ColorsPalet.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero() => GlassCard(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
    glowAlignment: Alignment.bottomLeft,
    glowAlpha: 0.30,
    glowRadius: 1.1,
    child: Column(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.20)),
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            color: Colors.white,
            size: 38,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Cuanlist',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'klik, klik. ',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
              TextSpan(text: 'Kelola Cuanmu Lebih Optimal!'),
            ],
          ),
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 15),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                _versi,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: ColorsPalet.labelBg.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 6, color: ColorsPalet.mintGreen),
                    SizedBox(width: 5),
                    Text(
                      'Versi Terbaru',
                      style: TextStyle(
                        color: ColorsPalet.mintGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _misi() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: _kartu(),
    child: const Column(
      children: [
        Text(
          'Misi Kami',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ColorsPalet.primaryNavy,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Membantu jutaan masyarakat Indonesia mencapai kebebasan '
          'finansial melalui pencatatan cashflow pintar, otomatisasi '
          'presisi, dan navigasi cuan tanpa ribet.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            height: 1.6,
            fontStyle: FontStyle.italic,
            color: ColorsPalet.textSecondary,
          ),
        ),
      ],
    ),
  );

  Widget _dampak() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: _kartu(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Dampak & Komunitas', style: _judul),
            Row(
              children: [
                Icon(Icons.trending_up, size: 16, color: _hijau),
                SizedBox(width: 4),
                Text(
                  'Real-time',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _hijau,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        const IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Stat(
                  label: 'Pengguna',
                  nilai: '250k+',
                  ket: 'Aktif Rutin',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _Stat(
                  label: 'Cashflow',
                  nilai: 'Rp 1.2T',
                  ket: 'Tercatat',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _Stat(
                  label: 'Rating',
                  nilai: '4.9',
                  ket: 'App & Play Store',
                  bintang: true,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _perusahaan() => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFEEF1FB),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFD5DEEE),
            borderRadius: BorderRadius.circular(12),
          ),
          // Ganti dengan foto kantor: ClipRRect + Image.asset(...)
          child: const Icon(
            Icons.apartment,
            color: ColorsPalet.primaryNavy,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PT Cuanlist Finansial Nusantara',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ColorsPalet.primaryNavy,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Ketintang, Surabaya',
                style: TextStyle(
                  fontSize: 13,
                  color: ColorsPalet.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _komunitas(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: const LinearGradient(
        colors: [Color(0xFFEFF3FF), Color(0xFFBFEBD9), Color(0xFFDCE9FB)],
      ),
    ),
    child: Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gabung Komunitas Cuan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: ColorsPalet.primaryNavy,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Tips finansial mingguan di Telegram',
                style: TextStyle(
                  fontSize: 12.5,
                  color: ColorsPalet.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        FilledButton.icon(
          onPressed: () {
            Clipboard.setData(const ClipboardData(text: _linkKomunitas));
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Link komunitas disalin: $_linkKomunitas'),
                ),
              );
          },
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF136F4E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Text(
            'Join',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          label: const Icon(Icons.north_east, size: 16),
        ),
      ],
    ),
  );
}

class _Pilar extends StatelessWidget {
  const _Pilar({
    required this.ikon,
    required this.bg,
    required this.warna,
    required this.judul,
    required this.isi,
    this.badge,
  });

  final IconData ikon;
  final Color bg;
  final Color warna;
  final String judul;
  final String isi;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: _kartu(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(ikon, size: 22, color: warna),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        judul,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: ColorsPalet.primaryNavy,
                        ),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3E8FF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badge!,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF3B4A8C),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isi,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: ColorsPalet.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.nilai,
    required this.ket,
    this.bintang = false,
  });

  final String label;
  final String nilai;
  final String ket;
  final bool bintang;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F2FB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ColorsPalet.textSecondary,
            ),
          ),
          const Spacer(),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                nilai,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: ColorsPalet.primaryNavy,
                ),
              ),
              if (bintang) ...[
                const SizedBox(width: 4),
                const Icon(Icons.star, size: 18, color: ColorsPalet.ratingStar),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            ket,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: bintang
                  ? ColorsPalet.textSecondary
                  : const Color(0xFF007A53),
            ),
          ),
        ],
      ),
    );
  }
}
