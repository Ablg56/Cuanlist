import 'package:flutter/material.dart';

import '../cuanlist_db.dart' as cuanlist;
import '../palete/color_palet.dart';
import '../auth/auth_locator.dart';
import '../auth/auth_repository.dart';
import '../views/dompet.dart';
import 'kelola_profil.dart';
import 'kelola_kategori.dart';
import 'kelola_pengingat.dart';
import 'faq.dart';
import 'tentang_cuanlist.dart';
import '../cuanlist_db.dart';
import '../models.dart' hide User;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Akun extends StatelessWidget {
  const Akun({super.key});

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _headerDariUser() {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      final token = user.getIdToken(true);

      // debugPrint('FIREBASE ID TOKEN: $token');
    }
    // Auth guard akan mengalihkan ke /masuk kalau belum login.
    if (user == null) return const SizedBox.shrink();

    return const _HeaderDariUser();
  }

  Future<void> _konfirmasiLogout(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Anda perlu masuk lagi untuk menggunakan Cuanlist.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: ColorsPalet.danger),
            ),
          ),
        ],
      ),
    );

    if (yakin == true && context.mounted) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        final cuanlist.CuanlistDb _db =  cuanlist.CuanlistDb();

        if (user != null) {
          await _db.deleteFCMToken(user.uid);
        }

        await authRepository.signOut();
        // Auth guard otomatis mengalihkan ke /masuk setelah signOut.
      } on AuthFailure catch (e) {
        if (context.mounted) _toast(context, e.message);
      } catch (_) {
        if (context.mounted) _toast(context, 'Gagal keluar, coba lagi');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _headerDariUser(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle('MANAJEMEN KEUANGAN'),
                  const _MenuKeuangan(),
                  const SizedBox(height: 20),
                  const _SectionTitle('DATA & KEAMANAN'),
                  _MenuCard(
                    items: [
                      _MenuItem(
                        icon: Icons.person_outline,
                        iconBg: ColorsPalet.bgIconProfilGreen,
                        title: 'Edit Profil',
                        subtitle: 'Edit Profil Anda',
                        onTap: () =>
                            Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(
                                builder: (_) => const KelolaProfil(),
                              ),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle('BANTUAN & INFORMASI'),
                  _MenuCard(
                    items: [
                      _MenuItem(
                        icon: Icons.help_outline,
                        iconBg: ColorsPalet.bgIconProfilBlue,
                        title: 'Pusat Bantuan & FAQ',
                        showArrow: false,
                        onTap: () =>
                            Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(
                                builder: (_) => const PusatBantuan(),
                              ),
                            ),
                      ),
                      _MenuItem(
                        icon: Icons.info_outline,
                        iconBg: ColorsPalet.bgIconProfilBlue,
                        title: 'Tentang Cuanlist',
                        showArrow: false,
                        onTap: () =>
                            Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(
                                builder: (_) => const TentangCuanlist(),
                              ),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _LogoutButton(onTap: () => _konfirmasiLogout(context)),
                  const SizedBox(height: 14),
                  const Center(
                    child: Text(
                      'Cuanlist Indonesia • Versi 2.4.0 (Build 984A)',
                      style: TextStyle(
                        fontSize: 12,
                        color: ColorsPalet.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 70), // ruang untuk tombol + di navbar
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderDariUser extends StatefulWidget {
  const _HeaderDariUser();

  @override
  State<_HeaderDariUser> createState() => _HeaderDariUserState();
}

class _HeaderDariUserState extends State<_HeaderDariUser> {
  final CuanlistDb _db = CuanlistDb();
  final User? _user = FirebaseAuth.instance.currentUser;
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _profil;
  Stream<List<Wallet>>? _wallets;
  Stream<List<CuanCategory>>? _categories;

  @override
  void initState() {
    super.initState();
    final u = _user;
    if (u == null) return;
    _profil =
        FirebaseFirestore.instance.collection('users').doc(u.uid).snapshots();
    _wallets = _db.watchWallets(u.uid);
    _categories = _db.watchCategories(u.uid);
  }

  String? _teks(Object? v) {
    final s = v is String ? v.trim() : '';
    return s.isEmpty ? null : s;
  }

  String _bergabung(User user, Map<String, dynamic>? data) {
    DateTime? t = user.metadata.creationTime;
    final c = data?['createdAt'];
    if (t == null && c is Timestamp) t = c.toDate();
    if (t == null) return '-';
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${bulan[t.month - 1]} ${t.year}';
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profil,
      builder: (context, profil) {
        final data = profil.data?.data();
        final email = user.email ?? _teks(data?['email']) ?? '-';
        final nama = _teks(data?['name']) ??
            _teks(user.displayName) ??
            email.split('@').first;
        final status = _teks(data?['status']) ?? 'Personal';
        final foto = _teks(data?['photoUrl']) ?? _teks(user.photoURL);

        return StreamBuilder<List<Wallet>>(
          stream: _wallets,
          builder: (context, wallets) {
            return StreamBuilder<List<CuanCategory>>(
              stream: _categories,
              builder: (context, cats) {
                return _ProfileHeader(
                  nama: nama,
                  email: email,
                  status: status,
                  photoUrl: foto,
                  dompetAktif:
                      wallets.hasData ? '${wallets.data!.length}' : '-',
                  kategori: cats.hasData ? '${cats.data!.length}' : '-',
                  bergabung: _bergabung(user, data),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _MenuKeuangan extends StatefulWidget {
  const _MenuKeuangan();

  @override
  State<_MenuKeuangan> createState() => _MenuKeuanganState();
}

class _MenuKeuanganState extends State<_MenuKeuangan> {
  final CuanlistDb _db = CuanlistDb();
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  Stream<List<CuanCategory>>? _categories;
  Stream<List<Wallet>>? _wallets;
  Stream<List<Reminder>>? _reminders;

  @override
  void initState() {
    super.initState();
    final u = _uid;
    if (u == null) return;
    _categories = _db.watchCategories(u);
    _wallets = _db.watchWallets(u);
    _reminders = _db.watchReminders(u);
  }

  void _buka(Widget halaman) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => halaman),
    );
  }

  /// "A, B" atau "A, B +2 lainnya"
  String _daftar(List<String> nama, {int maks = 2}) {
    if (nama.length <= maks) return nama.join(', ');
    return '${nama.take(maks).join(', ')} +${nama.length - maks} lainnya';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CuanCategory>>(
      stream: _categories,
      builder: (context, cats) {
        return StreamBuilder<List<Wallet>>(
          stream: _wallets,
          builder: (context, wallets) {
            return StreamBuilder<List<Reminder>>(
              stream: _reminders,
              builder: (context, reminders) {
                final kategori = cats.data;
                final bersama = wallets.data
                    ?.where((w) => w.isCollab == true || w.isShared)
                    .toList();
                final pengingat =
                    reminders.data?.where((r) => r.active).toList();

                final subKategori = kategori == null
                    ? 'Memuat...'
                    : kategori.isEmpty
                        ? 'Belum ada kategori'
                        : '${kategori.length} kategori pemasukan & pengeluaran';

                final subBersama = bersama == null
                    ? 'Memuat...'
                    : bersama.isEmpty
                        ? 'Belum ada dompet bersama'
                        : '${bersama.length} dompet bersama aktif '
                            '(${_daftar(bersama.map((w) => w.name).toList())})';

                final subPengingat = pengingat == null
                    ? 'Memuat...'
                    : pengingat.isEmpty
                        ? 'Belum ada pengingat'
                        : _daftar(pengingat.map((r) => r.name).toList());

                return _MenuCard(
                  items: [
                    _MenuItem(
                      icon: Icons.category_outlined,
                      iconBg: ColorsPalet.bgIconProfilBlue,
                      title: 'Kelola Kategori',
                      subtitle: subKategori,
                      onTap: () => _buka(const KelolaKategori()),
                    ),
                    _MenuItem(
                      icon: Icons.group_outlined,
                      iconBg: ColorsPalet.bgIconProfilGreen,
                      title: 'Kolaborasi Dompet',
                      subtitle: subBersama,
                      badge: (bersama != null && bersama.isNotEmpty)
                          ? 'Aktif'
                          : null,
                      onTap: () => _buka(const Dompet()),
                    ),
                    _MenuItem(
                      icon: Icons.calendar_month_outlined,
                      iconBg: ColorsPalet.bgIconProfilBlue,
                      title: 'Pengingat Pembayaran Rutin',
                      subtitle: subPengingat,
                      onTap: () => _buka(const Pengingat()),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

/// ===================== HEADER =====================
class _ProfileHeader extends StatelessWidget {
  final String nama, email, status, dompetAktif, kategori, bergabung;
  final String? photoUrl; // <- baru

  const _ProfileHeader({
    required this.nama,
    required this.email,
    required this.status,
    required this.dompetAktif,
    required this.kategori,
    required this.bergabung,
    this.photoUrl,
  });

  @override
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      width: double.infinity,
      padding: EdgeInsets.zero, // padding sudah diatur di dalam
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      glowAlignment: Alignment.topRight,
      glowAlpha: 0.30,
      glowRadius: 1.1,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  _Avatar(photoUrl: photoUrl),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nama,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsPalet.labelBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                status,
                                style: const TextStyle(
                                  color: ColorsPalet.mintGreen,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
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
              const SizedBox(height: 18),
              Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
              const SizedBox(height: 14),
              IntrinsicHeight(
                child: Row(
                  children: [
                    _StatItem(value: dompetAktif, label: 'Dompet Aktif'),
                    _verticalDivider(),
                    _StatItem(value: kategori, label: 'Kategori'),
                    _verticalDivider(),
                    _StatItem(value: bergabung, label: 'Bergabung'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _verticalDivider() =>
      VerticalDivider(color: Colors.white.withValues(alpha: 0.12), width: 1);
}

//foto profil
class _Avatar extends StatelessWidget {
  const _Avatar({this.photoUrl});
  final String? photoUrl;

  Widget _ikon() => const ColoredBox(
    color: Color(0xFF2B3A55),
    child: Center(child: Icon(Icons.person, size: 38, color: Colors.white70)),
  );

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white24,
      ),
      child: ClipOval(
        child: SizedBox(
          width: 68,
          height: 68,
          child: url == null
              ? _ikon()
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  // Kalau link rusak atau gagal dimuat, tampilkan ikon.
                  errorBuilder: (context, error, stack) => _ikon(),
                  loadingBuilder: (context, child, progress) =>
                      progress == null ? child : _ikon(),
                ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value, label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: ColorsPalet.mintGreen,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// ===================== MENU =====================
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 5),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: ColorsPalet.textSecondary,
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String? subtitle;
  final String? badge;
  final bool showArrow;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.badge,
    this.showArrow = true,
  });
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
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
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              _MenuTile(item: items[i]),
              if (i != items.length - 1)
                const Divider(height: 1, color: Color(0xFFF0F1F6)),
            ],
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item.iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                item.icon,
                size: 20,
                color: ColorsPalet.iconProfilBlue,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ColorsPalet.primaryNavy,
                    ),
                  ),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: ColorsPalet.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (item.badge != null)
              Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: ColorsPalet.mintGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.badge!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ColorsPalet.iconProfilGreen,
                  ),
                ),
              ),
            if (item.showArrow)
              const Icon(
                Icons.chevron_right,
                size: 22,
                color: ColorsPalet.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

/// ===================== LOGOUT =====================
class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ColorsPalet.dangerBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ColorsPalet.dangerBorder),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout, size: 20, color: ColorsPalet.danger),
              SizedBox(width: 8),
              Text(
                'Keluar dari Akun',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: ColorsPalet.danger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
