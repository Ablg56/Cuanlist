import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../palete/color_palet.dart';
import '../report/csv_saver.dart';
import '../report/report_csv.dart';
import '../report/report_locator.dart';
import '../report/report_repository.dart';
import 'laporan_widgets/category_breakdown.dart';
import 'laporan_widgets/category_spending_list.dart';
import 'laporan_widgets/empty_state.dart';
import 'laporan_widgets/error_state.dart';
import 'laporan_widgets/filter_bottom_sheet.dart';
import 'laporan_widgets/loading_state.dart';
import 'laporan_widgets/net_cashflow_card.dart';
import 'laporan_widgets/period_dropdown.dart';
import 'laporan_widgets/report_filter.dart';
import 'laporan_widgets/report_math.dart';
import 'laporan_widgets/weekly_dynamics_chart.dart';
import 'widget/appbar_beranda.dart';

/// Halaman Laporan (Tahap 1): kerangka, dropdown periode, kartu Arus Kas Bersih,
/// grafik dinamika mingguan, dan daftar pengeluaran berdasarkan kategori.
class Laporan extends StatefulWidget {
  const Laporan({super.key});

  @override
  State<Laporan> createState() => _LaporanState();
}

class _LaporanState extends State<Laporan> {
  final ReportRepository _repo = reportRepository;

  DateTime _selected = DateTime(DateTime.now().year, DateTime.now().month, 1);
  ReportFilter _filter = ReportFilter.none();
  List<Wallet> _wallets = [];
  List<CuanCategory> _categories = [];
  CashflowReport? _report;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  int _requestCount = 0;

  /// monthKey (tahun*100+bulan) dari bulan terpilih, sudah ternormalisasi.
  int get _selectedKey => PeriodDropdown.monthKey(_selected);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final myRequest = ++_requestCount;
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
        _report = null;
      });
    }

    try {
      final wallets = await _repo.loadWallets();
      final categories = await _repo.loadCategories();
      final ids = walletIdsFor(_filter, wallets);
      final report = await _repo.loadReport(
        walletIds: ids,
        year: _selected.year,
        month: _selected.month,
        categoryIds: _filter.categoryIds,
      );
      if (!mounted || myRequest != _requestCount) return;
      setState(() {
        _wallets = wallets;
        _categories = categories;
        _report = report;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || myRequest != _requestCount) return;
      setState(() {
        _error = e is ReportFailure
            ? e.message
            : 'Gagal memuat laporan, coba lagi';
        _loading = false;
      });
    }
  }

  void _onUbahBulan(int monthKey) {
    setState(() {
      _selected = PeriodDropdown.fromMonthKey(monthKey);
    });
    _load();
  }

  void _onCobaLagi() => _load();

  void _onFilter() async {
    final hasil = await showFilterSheet(
      context: context,
      wallets: _wallets,
      categories: _categories,
      current: _filter,
    );
    if (!mounted) return;
    if (hasil != null) {
      setState(() => _filter = hasil);
      _load();
    }
  }

  void _onAturUlangFilter() {
    setState(() => _filter = ReportFilter.none());
    _load();
  }

  Future<void> _onUnduhCsv() async {
    final report = _report;
    if (report == null || report.transactions.isEmpty) {
      _showSnack('Tidak ada data untuk diunduh');
      return;
    }
    if (_saving) return;

    final walletNames = <String, String>{
      for (final w in _wallets) w.id: w.name,
    };
    final csv = buildReportCsv(report.transactions, walletNames);
    final bulan = _selected.month.toString().padLeft(2, '0');
    final fileName = 'cuanlist_laporan_${_selected.year}-$bulan.csv';

    setState(() => _saving = true);
    final result = await saveCsv(csv, fileName);
    if (!mounted) return;
    setState(() => _saving = false);

    switch (result) {
      case CsvSaveResult.saved:
        _showSnack('Laporan disimpan');
      case CsvSaveResult.cancelled:
        break;
      case CsvSaveResult.failed:
        _showSnack(
          'Gagal menyimpan laporan',
          action: SnackBarAction(
            label: 'Salin',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: csv));
            },
          ),
        );
    }
  }

  void _showSnack(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), action: action));
  }

  bool get _isKosong =>
      !_loading &&
      _error == null &&
      _report != null &&
      _report!.transactions.isEmpty;

  /// Minggu berjalan (0-3) hanya bila bulan terpilih = bulan berjalan, else null.
  int? get _currentWeekIndex {
    final now = DateTime.now();
    if (_selected.year != now.year || _selected.month != now.month) return null;
    final d = now.day;
    if (d <= 7) return 0;
    if (d <= 14) return 1;
    if (d <= 21) return 2;
    return 3;
  }

  String _dompetRingkas() {
    if (_filter.walletIds.isEmpty) return 'Semua';
    final nama = _filter.walletIds
        .where((id) => _wallets.any((w) => w.id == id))
        .map((id) => _wallets.firstWhere((w) => w.id == id).name)
        .toList();
    if (nama.length <= 2) return nama.join(', ');
    return '${nama.length} dompet';
  }

  String _kategoriRingkas() {
    if (_filter.categoryIds.isEmpty) return 'Semua';
    final nama = _filter.categoryIds
        .where((id) => _categories.any((c) => c.id == id))
        .map((id) => _categories.firstWhere((c) => c.id == id).name)
        .toList();
    if (nama.length <= 2) return nama.join(', ');
    return '${nama.length} kategori';
  }

  IconData? _ikonKategori(String namaKategori) {
    final n = namaKategori.trim().toLowerCase();
    final cocok = _categories
        .where(
          (c) => c.type == TxType.expense && c.name.trim().toLowerCase() == n,
        )
        .firstOrNull;
    return kIkonKategori[cocok?.icon];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(),
      backgroundColor: ColorsPalet.backgroundLight,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ANALISIS KEUANGAN',
                      style: TextStyle(
                        color: ColorsPalet.primaryTeal,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Laporan Cashflow',
                            style: TextStyle(
                              color: ColorsPalet.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Stack(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.filter_list_outlined,
                                color: ColorsPalet.textSecondary,
                              ),
                              onPressed: _onFilter,
                            ),
                            if (_filter.isActive)
                              const Positioned(
                                right: 8,
                                top: 8,
                                child: CircleAvatar(
                                  radius: 5,
                                  backgroundColor: ColorsPalet.primaryTeal,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PeriodDropdown(
                      selected: _selectedKey,
                      onChanged: _onUbahBulan,
                    ),
                    if (_filter.isActive) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Dompet: ${_dompetRingkas()}  ·  '
                              'Kategori: ${_kategoriRingkas()}',
                              style: TextStyle(
                                fontSize: 12,
                                color: ColorsPalet.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _onAturUlangFilter,
                            child: Text(
                              'Atur ulang',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: ColorsPalet.primaryTeal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    _konten(),
                  ],
                ),
              ),
              const SizedBox(height: 84), // navbar (60) + ruang di bawah FAB
            ],
          ),
        ),
      ),
    );
  }

  Widget _konten() {
    if (_loading) return const LoadingState();
    if (_error != null) return ErrorState(_error!, _onCobaLagi);
    if (_isKosong) {
      return EmptyState(
        title: _filter.isActive
            ? 'Tidak ada transaksi untuk filter ini'
            : 'Belum ada transaksi bulan ini',
        actionLabel: _filter.isActive ? 'Atur ulang filter' : null,
        onAction: _filter.isActive ? _onAturUlangFilter : null,
      );
    }
    return Column(
      children: [
        NetCashflowCard(income: _report!.income, expense: _report!.expense),
        const SizedBox(height: 16),
        WeeklyDynamicsChart(
          weeks: weeklyTotals(
            _report!.transactions,
            _selected.year,
            _selected.month,
          ),
          currentWeekIndex: _currentWeekIndex,
        ),
        const SizedBox(height: 16),
        CategorySpendingList(
          rows: buildCategoryRows(
            _report!.expenseByCategory,
            _report!.transactions,
          ),
          categoryCount: categoryCount(_report!.expenseByCategory),
          iconFor: _ikonKategori, // baru
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorsPalet.primaryTeal,
                    ),
                  )
                : const Icon(Icons.download_outlined, size: 20),
            label: Text(
              _saving ? 'Menyimpan...' : 'Unduh Laporan (CSV)',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: ColorsPalet.textPrimary,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: ColorsPalet.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: _saving ? null : _onUnduhCsv,
          ),
        ),
      ],
    );
  }
}
