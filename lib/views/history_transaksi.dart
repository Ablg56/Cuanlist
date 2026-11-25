import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../cuanlist_db.dart';
import '../models.dart';
import '../utils/transaksi_helper.dart';
import '../palete/color_palet.dart';

import 'widget/appbar_beranda.dart';
import 'widget/transaction_search.dart';
import 'widget/select_wallet.dart';
import 'widget/transaction_date_group.dart';
import 'tambah_transaksi.dart';

import 'dart:async';

class HistoryTransaksi extends StatefulWidget {
  final String? initialWalletId;

  const HistoryTransaksi({super.key, this.initialWalletId});
  @override
  State<HistoryTransaksi> createState() => _HistoryTransaksiState();
}

class _HistoryTransaksiState extends State<HistoryTransaksi> {
  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  DateTime? _filterFrom;
  DateTime? _filterTo;
  String _searchQuery = '';
  int _selectedAlur = 0;
  String? _selectedWalletId;

  StreamSubscription<List<CuanCategory>>? _catSub;
  Map<String, String?> _iconByCat = {}; // id kategori -> kunci ikon
  @override
  void didUpdateWidget(covariant HistoryTransaksi oldWidget) {
    super.didUpdateWidget(oldWidget);

    debugPrint('========== DEBUG HISTORY UPDATE ==========');
    debugPrint('Old Wallet ID : ${oldWidget.initialWalletId}');
    debugPrint('New Wallet ID : ${widget.initialWalletId}');

    if (oldWidget.initialWalletId != widget.initialWalletId) {
      setState(() {
        _selectedWalletId = widget.initialWalletId;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    _selectedWalletId = widget.initialWalletId;

    debugPrint('========== DEBUG HISTORY INIT ==========');
    debugPrint('Widget Initial Wallet ID : ${widget.initialWalletId}');
    debugPrint('Selected Wallet ID : $_selectedWalletId');

    final uid = userId;

    if (uid != null) {
      _catSub = CuanlistDb().watchCategories(uid).listen((list) {
        if (!mounted) return;

        setState(() {
          _iconByCat = {for (final c in list) c.id: c.icon};
        });
      });
    }
  }

  @override
  void dispose() {
    _catSub?.cancel();
    super.dispose();
  }

  // Stream<QuerySnapshot<Map<String, dynamic>>> _getTransactionStream() {
  //   if (userId == null) {
  //     return const Stream.empty();
  //   }

  //   return FirebaseFirestore.instance
  //       .collection('TRANSAKSI')
  //       .where('USER_ID', isEqualTo: userId)
  //       .snapshots();
  // }

  @override
  Widget build(BuildContext context) {
    final CuanlistDb _db = CuanlistDb();
    return Listener(
      onPointerDown: (_) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: ColorsPalet.backgroundLight,
        appBar: CustomAppBar(),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TransactionSearchWidget(
                hasDateFilter: _filterFrom != null || _filterTo != null,
                onSearch: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                onDateFilter: (from, to) {
                  setState(() {
                    _filterFrom = from;
                    _filterTo = to;
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildFilterChips(),
              const SizedBox(height: 10),
              PilihBankWidget(
                initialWalletId: _selectedWalletId,
                onWalletSelected: (walletId, walletName) {
                  setState(() {
                    _selectedWalletId = walletId;
                  });
                },
              ),
              const SizedBox(height: 10),
              Expanded(
                child: userId == null
                    ? const Center(child: Text('Pengguna belum login'))
                    : StreamBuilder<List<Wallet>>(
                        stream: _db.watchWallets(userId!),
                        builder: (context, walletSnapshot) {
                          if (walletSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }

                          if (walletSnapshot.hasError) {
                            return const Center(
                              child: Text('Gagal memuat dompet'),
                            );
                          }

                          final wallets = walletSnapshot.data ?? [];

                          // Semua dompet atau hanya dompet yang dipilih.
                          final walletIds = _selectedWalletId == null
                              ? wallets.map((w) => w.id).toList()
                              : [_selectedWalletId!];

                          final walletById = {
                            for (final wallet in wallets) wallet.id: wallet,
                          };

                          return StreamBuilder<List<HistCuanTransaction>>(
                            stream: _db.watchHistTransactions(
                              walletIds: walletIds,
                              type: _selectedAlur == 1
                                  ? TxType.expense
                                  : _selectedAlur == 2
                                  ? TxType.income
                                  : _selectedAlur == 3
                                  ? TxType.transfer
                                  : null,
                              from: _filterFrom,
                              to: _filterTo?.add(const Duration(days: 1)),
                              limit: 100,
                            ),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              if (snapshot.hasError) {
                                return const Center(
                                  child: Text('Gagal memuat transaksi'),
                                );
                              }

                              final transactions = snapshot.data ?? [];

                              final models = transactions.map((tx) {
                                return HistCuanTransaction.fromMap(
                                  tx.toHistoryMap(
                                    walletName:
                                        walletById[tx.walletId]?.name ?? '-',
                                    categoryIcon:
                                        _iconByCat[tx.categoryId], // baru
                                  ),
                                );
                              }).toList();

                              // Filter pencarian teks.
                              final filteredModels = models.where((tx) {
                                final query = _searchQuery.toLowerCase();

                                return tx.title.toLowerCase().contains(query) ||
                                    tx.category.toLowerCase().contains(query) ||
                                    tx.wallet.toLowerCase().contains(query);
                              }).toList();

                              return StreamBuilder<List<HistCuanTransaction>>(
                                stream: _db.watchHistTransactions(
                                  walletIds: _selectedWalletId == null
                                      ? wallets.map((w) => w.id).toList()
                                      : [_selectedWalletId!],
                                  from: DateTime(
                                    DateTime.now().year,
                                    DateTime.now().month,
                                    1,
                                  ),
                                  to: DateTime(
                                    DateTime.now().year,
                                    DateTime.now().month + 1,
                                    1,
                                  ),
                                  limit: 1000,
                                ),
                                builder: (context, monthlySnapshot) {
                                  if (monthlySnapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }

                                  if (monthlySnapshot.hasError) {
                                    return const Center(
                                      child: Text(
                                        'Gagal memuat ringkasan bulanan',
                                      ),
                                    );
                                  }

                                  final monthlyModels =
                                      (monthlySnapshot.data ?? [])
                                          .where(
                                            (tx) => tx.type != TxType.transfer,
                                          )
                                          .toList();
                                  return _buildGroupedTransactions(
                                    context,
                                    filteredModels,
                                    monthlyModels,
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // FILTER CHIPS
  Widget _buildFilterChips() {
    return SizedBox(
      height: 35,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip(0, 'Semua', _selectedAlur == 0),
          const SizedBox(width: 10),
          _buildFilterChip(
            1,
            'Pengeluaran',
            _selectedAlur == 1,
            Colors.red[800],
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            2,
            'Pemasukan',
            _selectedAlur == 2,
            Colors.green[600],
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            3,
            'Transfer',
            _selectedAlur == 3,
            Colors.yellow[600],
          ),
        ],
      ),
    );
  }

  // SATU FILTER CHIP
  Widget _buildFilterChip(
    int index,
    String label,
    bool isSelected, [
    Color? indicatorColor,
  ]) {
    return GestureDetector(
      onTap: () {
        setState(() => _selectedAlur = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? ColorsPalet.primaryNavy : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? Colors.transparent : ColorsPalet.borderUnfocuss,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (indicatorColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: indicatorColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[800],
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // PERULANGAN WIDGET KELOMPOK TANGGAL

  Widget _buildGroupedTransactions(
    BuildContext context,
    List<HistCuanTransaction> data,
    List<HistCuanTransaction> monthlyTransactions,
  ) {
    final groupedData = TransactionHelper.groupByDate(data);
    final dates = groupedData.keys.toList();

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(milliseconds: 400));
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 20),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildMonthlySummary(monthlyTransactions),
          ),

          if (data.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'Data tidak ditemukan',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            )
          else
            ...dates.map((tanggal) {
              return TransactionDateGroup(
                tanggal: tanggal,
                transactions: groupedData[tanggal]!,
                walletId: _selectedWalletId ?? '0',
                hideDailyTotal:
                    (_selectedWalletId == null || _selectedWalletId!.isEmpty) &&
                    (_selectedAlur == 3),
                onTransactionTap: (transaction) {
                  if (transaction.isTransfer) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Transaksi transfer belum bisa diedit'),
                      ),
                    );
                    return;
                  }

                  context.pushNamed('edit-transaksi', extra: transaction);
                },
              );
            }),
        ],
      ),
    );
  }

  Widget _buildMonthlySummary(List<HistCuanTransaction> transactions) {
    final summary = TransactionHelper.ringkasanBulanIni(transactions);

    final pemasukan = summary['pemasukan']!;
    final pengeluaran = summary['pengeluaran']!;
    final surplus = summary['surplus']!;

    final now = DateTime.now();

    const bulan = [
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

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // HEADER
          Row(
            children: [
              const Icon(
                Icons.calendar_month,
                color: Color(0xFF007A53),
                size: 27,
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  '${bulan[now.month - 1]} ${now.year}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF172033),
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD5F8EB),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Bulan Berjalan',
                  style: TextStyle(
                    color: Color(0xFF007A53),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Divider(color: Colors.grey.shade200, height: 1),

          const SizedBox(height: 14),

          // KARTU RINGKASAN
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  title: 'Pemasukan',
                  icon: Icons.arrow_downward,
                  amount: pemasukan,
                  color: Colors.green.shade800,
                  background: const Color(0xFFF4F5FC),
                  prefix: '+',
                ),
              ),

              const SizedBox(width: 5),

              Expanded(
                child: _summaryItem(
                  title: 'Pengeluaran',
                  icon: Icons.arrow_upward,
                  amount: pengeluaran,
                  color: Colors.red.shade700,
                  background: const Color(0xFFF4F5FC),
                  prefix: '-',
                ),
              ),

              const SizedBox(width: 5),

              Expanded(
                child: _summaryItem(
                  title: 'Surplus',
                  icon: Icons.attach_money,
                  amount: surplus.abs(),
                  color: surplus >= 0
                      ? Colors.green.shade800
                      : Colors.red.shade700,
                  background: const Color(0xFFF1F8F5),
                  prefix: surplus >= 0 ? '+' : '-',
                  highlighted: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem({
    required String title,
    required IconData icon,
    required int amount,
    required Color color,
    required Color background,
    required String prefix,
    bool highlighted = false,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 125),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlighted
              ? const Color(0xFFBBDDD0)
              : const Color(0xFFECEEF5),
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            '${prefix}Rp',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),

          const SizedBox(height: 3),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              TransactionHelper.formatRP(amount),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
