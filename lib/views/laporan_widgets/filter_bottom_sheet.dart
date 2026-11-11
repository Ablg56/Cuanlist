import 'package:flutter/material.dart';

import '../../models.dart';
import '../../palete/color_palet.dart';
import '../../report/report_filter.dart';

/// Tampilkan bottom sheet filter laporan dengan pilihan ganda (checkbox).
/// Kembalikan [ReportFilter] saat "Terapkan" ditekan, atau null jika dibatalkan.
Future<ReportFilter?> showFilterSheet({
  required BuildContext context,
  required List<Wallet> wallets,
  required List<CuanCategory> categories,
  required ReportFilter current,
}) {
  return showModalBottomSheet<ReportFilter>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _FilterBottomSheet(
        wallets: wallets,
        categories: categories,
        current: current,
      );
    },
  );
}

class _FilterBottomSheet extends StatefulWidget {
  const _FilterBottomSheet({
    required this.wallets,
    required this.categories,
    required this.current,
  });

  final List<Wallet> wallets;
  final List<CuanCategory> categories;
  final ReportFilter current;

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late Set<String> _walletIds;
  late Set<String> _categoryIds;

  final List<String> _allWalletIds = [];
  final List<String> _allCategoryIds = [];

  @override
  void initState() {
    super.initState();
    _walletIds = Set<String>.from(widget.current.walletIds);
    _categoryIds = Set<String>.from(widget.current.categoryIds);
    _allWalletIds.addAll(widget.wallets.map((w) => w.id));
    _allCategoryIds.addAll(widget.categories.map((c) => c.id));
  }

  List<CuanCategory> get _kategoriExpense {
    final hasil = widget.categories
        .where((c) => c.type == 'expense')
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return hasil;
  }

  List<CuanCategory> get _kategoriIncome {
    final hasil = widget.categories
        .where((c) => c.type == 'income')
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return hasil;
  }

  bool get _semuaDompet => _walletIds.isEmpty;
  bool get _semuaKategori => _categoryIds.isEmpty;

  void _toggleDompet(String id) {
    setState(() {
      _walletIds = toggleSelection(_walletIds, id, _allWalletIds);
    });
  }

  void _toggleKategori(String id) {
    setState(() {
      _categoryIds = toggleSelection(_categoryIds, id, _allCategoryIds);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (_, controller) {
        return Material(
          color: ColorsPalet.cardWhite,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle seret
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: ColorsPalet.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Text(
                  'Filter Laporan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ColorsPalet.textPrimary,
                  ),
                ),
              ),
              const Divider(height: 1, color: ColorsPalet.border),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Bagian Dompet
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          'Dompet',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: ColorsPalet.textPrimary,
                          ),
                        ),
                      ),
                      CheckboxListTile(
                        title: const Text(
                          'Semua dompet',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: ColorsPalet.textPrimary,
                          ),
                        ),
                        value: _semuaDompet,
                        activeColor: ColorsPalet.primaryTeal,
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: _semuaDompet
                            ? null
                            : (_) => setState(() => _walletIds = <String>{}),
                      ),
                      ...widget.wallets.map(
                        (w) => CheckboxListTile(
                              title: Text(
                                w.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: ColorsPalet.textPrimary,
                                ),
                              ),
                              value: _walletIds.contains(w.id),
                              activeColor: ColorsPalet.primaryTeal,
                              controlAffinity: ListTileControlAffinity.leading,
                              onChanged: (_) => _toggleDompet(w.id),
                            ),
                      ),
                      const SizedBox(height: 20),
                      // Bagian Kategori
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          'Kategori',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: ColorsPalet.textPrimary,
                          ),
                        ),
                      ),
                      CheckboxListTile(
                        title: const Text(
                          'Semua kategori',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: ColorsPalet.textPrimary,
                          ),
                        ),
                        value: _semuaKategori,
                        activeColor: ColorsPalet.primaryTeal,
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: _semuaKategori
                            ? null
                            : (_) => setState(() => _categoryIds = <String>{}),
                      ),
                      ..._buildSubjudulKategori(
                          'Pengeluaran', _kategoriExpense),
                      ..._buildSubjudulKategori(
                          'Pemasukan', _kategoriIncome),
                      const SizedBox(height: 24),
                      // Tombol Atur ulang / Terapkan
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setState(() {
                                  _walletIds = <String>{};
                                  _categoryIds = <String>{};
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ColorsPalet.textPrimary,
                                side: const BorderSide(color: ColorsPalet.border),
                                minimumSize: const Size(double.infinity, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Atur ulang'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                Navigator.pop(
                                  context,
                                  ReportFilter(
                                    walletIds: _walletIds,
                                    categoryIds: _categoryIds,
                                  ),
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: ColorsPalet.buttonPrimary,
                                foregroundColor: ColorsPalet.cardWhite,
                                minimumSize: const Size(double.infinity, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Terapkan'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildSubjudulKategori(
    String subjudul,
    List<CuanCategory> kategori,
  ) {
    if (kategori.isEmpty) return <Widget>[];
    return [
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Text(
          subjudul,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: ColorsPalet.textSecondary,
          ),
        ),
      ),
      ...kategori.map(
        (c) => CheckboxListTile(
              title: Text(
                c.name,
                style: const TextStyle(
                  fontSize: 14,
                  color: ColorsPalet.textPrimary,
                ),
              ),
              value: _categoryIds.contains(c.id),
              activeColor: ColorsPalet.primaryTeal,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (_) => _toggleKategori(c.id),
            ),
      ),
    ];
  }
}
