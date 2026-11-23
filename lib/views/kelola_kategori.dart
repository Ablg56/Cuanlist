import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../cuanlist_db.dart';
import '../models.dart';
import '../palete/color_palet.dart';

class KelolaKategori extends StatefulWidget {
  const KelolaKategori({super.key});

  @override
  State<KelolaKategori> createState() => _KelolaKategoriState();
}

class _KelolaKategoriState extends State<KelolaKategori> {
  final CuanlistDb _db = CuanlistDb();

  String _filter = TxType.expense;
  bool _loading = false;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  /// Kategori sistem (dipakai otomatis saat dompet dihapus): disembunyikan.
  static const _namaSistem = {'isi saldo', 'tarik saldo'};
  bool _kategoriSistem(CuanCategory c) =>
      _namaSistem.contains(c.name.trim().toLowerCase());

  void _pesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _formKategori({CuanCategory? kategori}) async {
    final namaController = TextEditingController(text: kategori?.name ?? '');
    // final iconController = TextEditingController(
    //   text: kategori?.icon ?? '📌',
    // );

    // final namaController = TextEditingController(text: kategori?.name ?? '');

    String jenis = kategori?.type ?? _filter;
    String? namaError;

    // Kategori lama (icon null / emoji) otomatis mulai dari 'other'
    String iconKey = kIkonKategori.containsKey(kategori?.icon)
        ? kategori!.icon!
        : 'other';

    // String jenis = kategori?.type ?? _filter;

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                kategori == null ? 'Tambah Kategori' : 'Edit Kategori',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nama Kategori'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: namaController,
                      decoration: InputDecoration(
                        hintText: 'Contoh: Belanja',
                        border: OutlineInputBorder(),
                        errorText: namaError,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Jenis Kategori'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: jenis,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: TxType.income,
                          child: Text('Pemasukan'),
                        ),
                        DropdownMenuItem(
                          value: TxType.expense,
                          child: Text('Pengeluaran'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => jenis = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Ikon'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final e in kIkonKategori.entries)
                          GestureDetector(
                            onTap: () => setDialogState(() => iconKey = e.key),
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: iconKey == e.key
                                    ? ColorsPalet.primaryNavy
                                    : ColorsPalet.backgroundLight,
                                border: Border.all(
                                  color: iconKey == e.key
                                      ? ColorsPalet.primaryNavy
                                      : const Color(0xFFE6E8F0),
                                ),
                              ),
                              child: Icon(
                                e.value,
                                size: 22,
                                color: iconKey == e.key
                                    ? Colors.white
                                    : ColorsPalet.primaryNavy,
                              ),
                            ),
                          ),
                      ],
                    ),
                    // const Text('Ikon (Emoji)'),
                    // const SizedBox(height: 8),
                    // TextField(
                    //   controller: iconController,
                    //   decoration: const InputDecoration(
                    //     hintText: 'Contoh: 🍔',
                    //     border: OutlineInputBorder(),
                    //   ),
                    // ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final nama = namaController.text.trim();
                    if (nama.isEmpty) return;
                    if (_namaSistem.contains(nama.toLowerCase())) {
                      setDialogState(
                        () => namaError = 'Nama ini dipakai oleh sistem',
                      );
                      return;
                    }
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (hasil == true) {
      final uid = _uid;
      if (uid == null) {
        _pesan('Silakan login terlebih dahulu.');
        return;
      }

      try {
        final data = CuanCategory(
          id: kategori?.id ?? '',
          name: namaController.text.trim(),
          type: jenis,
          icon: iconKey,
        );

        if (kategori == null) {
          await _db.addCategory(uid, data);
          _pesan('Kategori berhasil ditambahkan.');
        } else {
          await _db.updateCategory(uid, data);
          _pesan('Kategori berhasil diperbarui.');
        }
      } catch (e) {
        _pesan('Gagal menyimpan kategori: $e');
      }
    }

    // namaController.dispose();
    // iconController.dispose();
  }

  Future<void> _hapusKategori(CuanCategory kategori) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus kategori "${kategori.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (yakin != true) return;

    final uid = _uid;
    if (uid == null) return;

    try {
      await _db.deleteCategory(uid, kategori.id);
      _pesan('Kategori berhasil dihapus.');
    } catch (e) {
      _pesan('Gagal menghapus kategori: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;

    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Silakan login terlebih dahulu.')),
      );
    }

    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      appBar: AppBar(
        backgroundColor: ColorsPalet.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: ColorsPalet.primaryNavy),
        title: const Text(
          'Kelola Kategori',
          style: TextStyle(
            color: ColorsPalet.primaryNavy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _tabKategori('Pengeluaran', TxType.expense),
                  _tabKategori('Pemasukan', TxType.income),
                ],
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<CuanCategory>>(
              stream: _db.watchCategories(uid, type: _filter),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Gagal memuat kategori.'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final kategoriList = (snapshot.data ?? [])
                    .where((c) => !_kategoriSistem(c))
                    .toList();

                if (kategoriList.isEmpty) {
                  return const Center(child: Text('Belum ada kategori.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: kategoriList.length,
                  itemBuilder: (context, index) {
                    final kategori = kategoriList[index];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 5,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: ColorsPalet.backgroundLight,
                          child: Icon(
                            ikonDari(kategori.icon),
                            color: ColorsPalet.primaryNavy,
                          ),
                        ),
                        title: Text(
                          kategori.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: ColorsPalet.primaryNavy,
                          ),
                        ),
                        subtitle: Text(
                          _filter == TxType.income
                              ? 'Kategori pemasukan'
                              : 'Kategori pengeluaran',
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _formKategori(kategori: kategori);
                            } else if (value == 'delete') {
                              _hapusKategori(kategori);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 19),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 19,
                                  ),
                                  SizedBox(width: 8),
                                  Text('Hapus'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formKategori(),
        backgroundColor: ColorsPalet.primaryNavy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kategori'),
      ),
    );
  }

  Widget _tabKategori(String label, String type) {
    final aktif = _filter == type;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: aktif ? ColorsPalet.primaryNavy : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: aktif ? Colors.white : ColorsPalet.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
