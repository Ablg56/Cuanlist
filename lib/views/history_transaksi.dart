import 'package:rxdart/rxdart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../utils/transaksi_helper.dart';
import '../palete/color_palet.dart';
import '../models/transaksi_item_model.dart';

import 'widget/appbar_beranda.dart';
import 'widget/transaction_search.dart';
import 'widget/select_wallet.dart';
import 'widget/transaction_date_group.dart';

class HistoryTransaksi extends StatefulWidget {
  const HistoryTransaksi({super.key});

  @override
  State<HistoryTransaksi> createState() => _HistoryTransaksiState();
}

class _HistoryTransaksiState extends State<HistoryTransaksi> {
  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  DateTime? _filterFrom;
  DateTime? _filterTo;
  bool _isFocused = false;
  String _searchQuery = '';
  int _selectedAlur = 0;
  String? _selectedWalletId;
  String? _selectedWalletName;

  @override
  void initState() {
    super.initState();

    _searchFocusNode.addListener(() {
      if (!mounted) return;
      setState(() {
        _isFocused = _searchFocusNode.hasFocus;
      });
    });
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

  Map<String, Query<Map<String, dynamic>>> _buildTransactionQuery({
    String? walletId,
    String? alur,
    DateTime? from,
    DateTime? to,
    int? limit,
  }) {
    final collection = FirebaseFirestore.instance.collection('TRANSAKSI');

    Query<Map<String, dynamic>> allDataQuery = collection
        .where('USER_ID', isEqualTo: userId)
        .orderBy('TANGGAL', descending: true);

    Query<Map<String, dynamic>> filteredAlurQuery = allDataQuery;

    if (walletId != null && walletId.isNotEmpty) {
      filteredAlurQuery = filteredAlurQuery.where(
        'WALLET_ID',
        isEqualTo: walletId,
      );
    }

    if (alur != null) {
      filteredAlurQuery = filteredAlurQuery.where('ALUR', isEqualTo: alur);
    }

    if (from != null) {
      final startDate = DateTime(from.year, from.month, from.day);

      filteredAlurQuery = filteredAlurQuery.where(
        'TANGGAL',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
      );
    }

    if (to != null) {
      final endDate = DateTime(to.year, to.month, to.day + 1);

      filteredAlurQuery = filteredAlurQuery.where(
        'TANGGAL',
        isLessThan: Timestamp.fromDate(endDate),
      );
    }

    if (limit != null) {
      filteredAlurQuery = filteredAlurQuery.limit(limit);
    }

    return {'allData': allDataQuery, 'filteredAlur': filteredAlurQuery};
  }

  Query<Map<String, dynamic>> _buildTransferQuery({
    String? walletId,
    DateTime? from,
    DateTime? to,
  }) {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance
        .collection('TRANSFER')
        .where('USER_ID', isEqualTo: userId);

    if (walletId != null && walletId.isNotEmpty) {
      query = query.where(
        Filter.or(
          Filter('WALLET_ID_SUMBER', isEqualTo: walletId),
          Filter('WALLET_ID_TUJUAN', isEqualTo: walletId),
        ),
      );
    }

    if (from != null) {
      final startDate = DateTime(from.year, from.month, from.day);

      query = query.where(
        'TANGGAL',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
      );
    }

    if (to != null) {
      final endDate = DateTime(to.year, to.month, to.day + 1);

      query = query.where('TANGGAL', isLessThan: Timestamp.fromDate(endDate));
    }

    return query.orderBy('TANGGAL', descending: true);

    return query.orderBy('TANGGAL', descending: true);
  }

  @override
  Widget build(BuildContext context) {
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
                onWalletSelected: (walletId, walletName) {
                  setState(() {
                    _selectedWalletId = walletId;
                    _selectedWalletName = walletName;
                  });
                },
              ),
              const SizedBox(height: 10),
              Expanded(
                child: StreamBuilder<List<QuerySnapshot<Map<String, dynamic>>>>(
                  stream: CombineLatestStream.list([
                    // 1. Semua transaksi biasa untuk Monthly Summary
                    _buildTransactionQuery(
                      walletId: null,
                      alur: null,
                      from: _filterFrom,
                      to: _filterTo,
                    )['allData']!.snapshots(),

                    // 2. Transaksi biasa untuk daftar transaksi
                    _buildTransactionQuery(
                      walletId: _selectedWalletId,
                      alur: _selectedAlur == 1
                          ? 'KELUAR'
                          : _selectedAlur == 2
                          ? 'MASUK'
                          : _selectedAlur == 3
                          ? 'TRANSFER'
                          : null,
                      from: _filterFrom,
                      to: _filterTo,
                    )['filteredAlur']!.snapshots(),

                    // 3. Transfer berdasarkan wallet sumber atau tujuan
                    _buildTransferQuery(
                      walletId: _selectedWalletId,
                      from: _filterFrom,
                      to: _filterTo,
                    ).snapshots(),
                  ]),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Gagal mengambil data:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    final allDocs = snapshot.data?[0].docs ?? [];
                    final filteredDocs = snapshot.data?[1].docs ?? [];
                    final transferDocs = snapshot.data?[2].docs ?? [];

                    final allTransactions = allDocs.map((doc) {
                      return {...doc.data(), 'id': doc.id};
                    }).toList();

                    final filteredTransactions = filteredDocs.map((doc) {
                      return {...doc.data(), 'id': doc.id};
                    }).toList();

                    // debugPrint('Wallet dipilih: $_selectedWalletId');

                    // for (final item in allTransactions) {
                    //   debugPrint(
                    //     'ID Transaksi: ${item['id']} | '
                    //     'Wallet ID: ${item['walletId']} | '
                    //     'Nama Wallet: ${item['WALLET_NAMA']}',
                    //   );
                    // }
                    // Urutkan transaksi dari tanggal terbaru ke terlama
                    allTransactions.sort((a, b) {
                      final tanggalA = a['TANGGAL'];
                      final tanggalB = b['TANGGAL'];

                      if (tanggalA == null || tanggalB == null) {
                        return 0;
                      }

                      final dateA = (tanggalA as Timestamp).toDate();
                      final dateB = (tanggalB as Timestamp).toDate();

                      return dateB.compareTo(dateA);
                    });

                    // Monthly Summary: transaksi biasa berdasarkan wallet
                    final walletFilteredData = allTransactions.where((item) {
                      final transactionWalletId =
                          item['WALLET_ID']?.toString().trim() ?? '';

                      return _selectedWalletId == null ||
                          _selectedWalletId!.isEmpty ||
                          transactionWalletId == _selectedWalletId;
                    }).toList();

                    // TRANSFER: wallet semua atau wallet tertentu
                    final walletTransferTransactions = transferDocs
                        .where((doc) {
                          final data = doc.data();

                          // Jika semua wallet, ambil seluruh transfer.
                          if (_selectedWalletId == null ||
                              _selectedWalletId!.isEmpty) {
                            return true;
                          }

                          // Jika wallet tertentu, cek sumber atau tujuan.
                          return data['WALLET_ID_SUMBER'] ==
                                  _selectedWalletId ||
                              data['WALLET_ID_TUJUAN'] == _selectedWalletId;
                        })
                        .map((doc) {
                          final data = doc.data();

                          final sumber = data['WALLET_ID_SUMBER']?.toString();
                          final tujuan = data['WALLET_ID_TUJUAN']?.toString();

                          // Tentukan arah transfer berdasarkan wallet.
                          final bool isOutgoing =
                              _selectedWalletId != null &&
                              _selectedWalletId!.isNotEmpty &&
                              sumber == _selectedWalletId;

                          final bool isIncoming =
                              _selectedWalletId != null &&
                              _selectedWalletId!.isNotEmpty &&
                              tujuan == _selectedWalletId;

                          return {
                            ...data,
                            'id': doc.id,

                            // Wallet semua tidak memiliki arah masuk/keluar.
                            // Arah baru ditentukan jika wallet tertentu dipilih.
                            'ALUR': isOutgoing
                                ? 'KELUAR'
                                : isIncoming
                                ? 'MASUK'
                                : 'TRANSFER',

                            'KATEGORI_NAMA': 'Transfer',
                            'KETERANGAN': isOutgoing
                                ? 'Transfer ke wallet lain'
                                : isIncoming
                                ? 'Transfer dari wallet lain'
                                : 'Transfer antar wallet',

                            'JENIS_TRANSAKSI': 'TRANSFER',
                          };
                        })
                        .toList();
                    // Transfer hanya dihitung untuk wallet tertentu.
                    final monthlyTransferData =
                        (_selectedWalletId == null ||
                            _selectedWalletId!.isEmpty)
                        ? <Map<String, dynamic>>[]
                        : walletTransferTransactions;

                    // Gabungkan transaksi biasa dan transfer.
                    final monthlySummaryData = [
                      ...walletFilteredData,
                      ...monthlyTransferData,
                    ];

                    final walletModels = monthlySummaryData
                        .map((e) => TransactionItemModel.fromMap(e))
                        .toList();

                    List<Map<String, dynamic>> filteredTransferTransactions;

                    if (_selectedAlur == 3) {
                      // Tab Transfer: hanya collection TRANSFER.
                      filteredTransferTransactions = walletTransferTransactions;
                    } else if (_selectedAlur == 1) {
                      // Tab Pengeluaran.
                      filteredTransferTransactions = walletTransferTransactions
                          .where((item) {
                            return item['ALUR'] == 'KELUAR';
                          })
                          .toList();
                    } else if (_selectedAlur == 2) {
                      // Tab Pemasukan.
                      filteredTransferTransactions = walletTransferTransactions
                          .where((item) {
                            return item['ALUR'] == 'MASUK';
                          })
                          .toList();
                    } else {
                      // Tab Semua.
                      filteredTransferTransactions = walletTransferTransactions;
                    }

                    // Gabungkan berdasarkan tab.
                    final combinedTransactions = _selectedAlur == 3
                        ? filteredTransferTransactions
                        : [
                            ...filteredTransactions,
                            ...filteredTransferTransactions,
                          ];

                    // Terapkan pencarian
                    final filteredData = combinedTransactions.where((item) {
                      final ket =
                          (item['KETERANGAN'] ?? item['KATEGORI_NAMA'] ?? '')
                              .toString()
                              .toLowerCase();

                      return ket.contains(_searchQuery.toLowerCase());
                    }).toList();

                    // Urutkan berdasarkan tanggal terbaru
                    filteredData.sort((a, b) {
                      final tanggalA = a['TANGGAL'];
                      final tanggalB = b['TANGGAL'];

                      if (tanggalA == null || tanggalB == null) return 0;

                      return (tanggalB as Timestamp).compareTo(
                        tanggalA as Timestamp,
                      );
                    });

                    final filteredModels = filteredData
                        .map((e) => TransactionItemModel.fromMap(e))
                        .toList();

                    return _buildGroupedTransactions(
                      context,
                      filteredModels,
                      walletModels,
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

  // SEARCH BAR
  Widget _buildSearchBar() {
    return SizedBox(
      height: 50,
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
        decoration: InputDecoration(
          labelText: 'Cari Transaksi...',
          prefixIcon: Icon(
            Icons.search,
            color: _isFocused
                ? ColorsPalet.primaryNavy
                : ColorsPalet.borderUnfocuss,
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    });
                  },
                ),

              IconButton(
                icon: const Icon(Icons.tune),
                color: _isFocused ? ColorsPalet.primaryNavy : Colors.grey,
                onPressed: () {
                  print('Tombol filter diklik!');
                },
              ),
            ],
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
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
    List<TransactionItemModel> data,
    List<TransactionItemModel> allTransactions,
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
          // Ringkasan bulanan tetap ditampilkan
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildMonthlySummary(allTransactions),
          ),

          // Pengecekan data hasil filter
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

                hideDailyTotal:
                    (_selectedWalletId == null || _selectedWalletId!.isEmpty) &&
                    (_selectedAlur == 3 || _selectedAlur == 0),

                onTransactionTap: (transaction) {
                  debugPrint('Transaksi dipilih: ${transaction.title}');
                },
              );
            }),
        ],
      ),
    );
  }

  Widget _buildMonthlySummary(List<TransactionItemModel> transactions) {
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
                  icon: Icons.savings_outlined,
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

  // ==========================================
  // SATU KARTU RINGKASAN
  // ==========================================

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
