import 'package:flutter/material.dart';

import 'dart:ui';

class ColorsPalet {
  // static const Color accentCoral = Color(0xFFFF5A5F); // Tombol Beli / Diskon
  // static const Color cardWhite = Color(0xFFFFFFFF); // Background Card Produk
  static const Color primaryNavy = Color(0xFF0A2540); // Brand / Header Utama
  static const Color backgroundLight = Color(0xFFF4F6F8); // Background Scaffold
  static const Color textSecondary = Color(
    0xFF4A5568,
  ); // Teks Deskripsi / Abu-abu
  static const Color borderUnfocuss = Color(0x4DBBCABF);
  static const Color textAbu = Color(0xFF6C7A71);
  static const Color bgAppbar = Color(0xFFF8F9FF);
  static const Color cardWhite = Color(0xFFFFFFFF); // Background Card Produk
  static const Color unreadNotifMain = Color.fromARGB(
    255,
    17,
    17,
    17,
  ); // Background Card Produk
  static const Color readedNotifMain = Color.fromARGB(
    207,
    74,
    74,
    74,
  ); // Background Card Produk
  static const Color readedNotifbg = Color.fromARGB(
    80,
    208,
    208,
    208,
  ); // Background Card Produk

  // Warna Status / Penunjang Umum
  static const Color successGreen = Color(
    0xFF2ECC71,
  ); // Status Berhasil / Stok Ada
  static const Color labelBg = Color(0xFF128855); // Bintang
  static const Color mintGreen = Color(0xFF4ADE9C); // Bintang
  static const Color ratingStar = Color(0xFFFFC107); // Bintang

  // Warna Auth / Form
  static const Color primaryTeal = Color(
    0xFF135452,
  ); // Brand teal logo / focus input
  static const Color buttonPrimary = Color(0xFF0D2F26); // Tombol primary
  static const Color textPrimary = Color(0xFF0C2340); // Teks utama / judul
  static const Color border = Color(0xFFE2E8F0); // Border input / kartu
  static const Color error = Color(0xFFBA1A1A); // Pesan error

  // Warna Tab Switcher
  static const Color tabBackground = Color(0xFFE8EEF6); // Latar kontainer tab
  //warning
  static const Color danger = Color(0xFFC62828);
  static const Color dangerBg = Color(0xFFFDEEF1);
  static const Color dangerBorder = Color(0xFFF3B8C0);

  ///

  static const Color bgIconProfilBlue = Color(
    0xFFEAEDFF,
  ); // bg icon profil card biru
  static const Color iconProfilBlue = Color(
    0xFF131B2E,
  ); // icon profil card biru
  static const Color bgIconProfilGreen = Color(
    0xFFE4FEF3,
  ); // bg icon profil card hijau
  static const Color iconProfilGreen = Color(
    0xFF006C49,
  ); // icon profil card hijau

  // Warna halaman Laporan (dari pengukuran desain Stitch)
  static const Color surfaceDark = Color(
    0xFF121B2B,
  ); // latar kartu Arus Kas Bersih
  static const Color inflowGreen = Color(0xFF007A55); // batang pemasukan
  static const Color inflowLight = Color(0xFF5EEAD4); // bilah rasio inflow
  static const Color outflowRed = Color(0xFFF43F5E); // batang pengeluaran
  static const Color category1 = Color(0xFFF59E0B); // progres kategori 1
  static const Color category2 = Color(0xFF2563EB); // progres kategori 2
  static const Color category3 = Color(0xFF8B5CF6); // progres kategori 3
  static const Color category4 = Color(0xFF10B981); // progres kategori 4
  static const Color category5 = Color(0xFF64748B); // progres kategori 5
}

//icon kategori
const kIkonKategori = <String, IconData>{
  'restaurant': Icons.restaurant,
  'car': Icons.directions_car_outlined,
  'bolt': Icons.bolt,
  'movie': Icons.movie_outlined,
  'shopping': Icons.shopping_bag_outlined,
  'health': Icons.medical_services_outlined,
  'payments': Icons.payments_outlined,
  'work': Icons.work_outline,
  'savings': Icons.savings_outlined,
  'other': Icons.sell_outlined,
};
const IconData kIkonTransfer = Icons.swap_horiz;

IconData ikonDari(String? key) => kIkonKategori[key] ?? Icons.sell_outlined;

//card biru sinar hijau
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.baseColor,
    this.glowColor,
    this.glowAlignment = Alignment.topRight,
    this.glowAlpha = 0.25,
    this.glowRadius = 1.0,
    this.blur = 20,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  /// Warna dasar kartu (default: navy transparan).
  final Color? baseColor;

  /// Warna glow (default: mint green).
  final Color? glowColor;

  /// Posisi pusat glow, misal Alignment.topRight / bottomLeft.
  final Alignment glowAlignment;

  /// Kekuatan glow (0.0 - 1.0).
  final double glowAlpha;

  /// Besar sebaran glow, makin besar makin menyebar.
  final double glowRadius;

  /// Kekuatan blur kaca.
  final double blur;

  final VoidCallback? onTap;

  @override
  @override
  Widget build(BuildContext context) {
    final base = baseColor ?? ColorsPalet.primaryNavy;
    final glow = glowColor ?? ColorsPalet.mintGreen;

    final baseSolid = base.withValues(alpha: 1.0);
    // glow dicampur ke atas navy, jadi hasilnya tetap solid, bukan transparan
    final glowCenter = Color.alphaBlend(
      glow.withValues(alpha: glowAlpha),
      baseSolid,
    );
    final glowMid = Color.alphaBlend(
      glow.withValues(alpha: glowAlpha * 0.35),
      baseSolid,
    );

    return Container(
      width: width,
      height: height,
      margin: margin,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Ink(
                padding: padding,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: glowAlignment,
                    radius: glowRadius,
                    colors: [glowCenter, glowMid, baseSolid],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
