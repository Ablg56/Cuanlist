import '../utils/transaksi_helper.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../palete/color_palet.dart';
import '../blocs/histori_transaksi/history_bloc.dart';
import '../blocs/histori_transaksi/history_state.dart';
import '../blocs/histori_transaksi/history_event.dart';
import '../models/transaksi_item_model.dart';

import 'widget/appbar_beranda.dart';
import 'widget/select_wallet.dart';

import 'widget/transaction_date_group.dart';

class HistoryTransaksi extends StatelessWidget {
  const HistoryTransaksi({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HistoryBloc()..add(FetchHistoryEvent('user_01')),
      child: const HistoryView(),
    );
  }
}

class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  final TextEditingController _searchController = TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  bool _isFocused = false;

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

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: ColorsPalet.backgroundLight,

        appBar: CustomAppBar(
          namaUser: 'Vestia Zeta',
          imageUrl: 'https://i.pinimg.com/736x/81/4d/2c/814d2ccf513abce384bface631ab281c.jpg',
          onNotificationTap: () {},
        ),

        body: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: BlocBuilder<HistoryBloc, HistoryState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSearchBar(context),

                  const SizedBox(height: 10),

                  _buildFilterChips(context, state),

                  const SizedBox(height: 10),

                  const PilihBankWidget(),

                  const SizedBox(height: 10),

                  Expanded(child: _buildHistoryContent(context, state)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // SEARCH BAR
  Widget _buildSearchBar(BuildContext context) {
    return SizedBox(
      height: 50,
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (value) {
          context.read<HistoryBloc>().add(SearchHistoryEvent(value));
        },
        decoration: InputDecoration(
          labelText: 'Cari Transaksi...',
          prefixIcon: Icon(
            Icons.search,
            color: _isFocused
                ? ColorsPalet.primaryNavy
                : ColorsPalet.borderUnfocuss,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();

                    context.read<HistoryBloc>().add(SearchHistoryEvent(''));
                  },
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  // FILTER CHIPS
  Widget _buildFilterChips(BuildContext context, HistoryState state) {
    return SizedBox(
      height: 35,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip(context, 0, 'Semua', state.selectedAlur == 0),
          const SizedBox(width: 10),

          _buildFilterChip(
            context,
            1,
            'Pengeluaran',
            state.selectedAlur == 1,
            Colors.red[800],
          ),
          const SizedBox(width: 10),

          _buildFilterChip(
            context,
            2,
            'Pemasukan',
            state.selectedAlur == 2,
            Colors.green[600],
          ),
          const SizedBox(width: 10),

          _buildFilterChip(
            context,
            3,
            'Transfer',
            state.selectedAlur == 3,
            Colors.yellow[600],
          ),
        ],
      ),
    );
  }

  // SATU FILTER CHIP
  Widget _buildFilterChip(
    BuildContext context,
    int index,
    String label,
    bool isSelected, [
    Color? indicatorColor,
  ]) {
    return GestureDetector(
      onTap: () {
        context.read<HistoryBloc>().add(ChangeAlurFilterEvent(index));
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

  // KONTEN HISTORY
  Widget _buildHistoryContent(BuildContext context, HistoryState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Gagal mengambil data:\n${state.errorMessage}',
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: () {
                context.read<HistoryBloc>().add(FetchHistoryEvent('user_01'));
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (state.filteredData.isEmpty) {
      return const Center(
        child: Text(
          'Data tidak ditemukan',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return _buildGroupedTransactions(
      context,
      state.filteredData,
      state.historyList,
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
        context.read<HistoryBloc>().add(FetchHistoryEvent('user_01'));
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 20),
        itemCount: dates.length + 1,

        itemBuilder: (context, index) {
          // RINGKASAN BULANAN
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildMonthlySummary(allTransactions),
            );
          }

          // GROUP TRANSAKSI
          final tanggal = dates[index - 1];

          return TransactionDateGroup(
            tanggal: tanggal,
            transactions: groupedData[tanggal]!,
            onTransactionTap: (transaction) {
              debugPrint('Transaksi dipilih: ${transaction.title}');
            },
          );
        },
      ),
    );
  }

  // ==========================================
  // WIDGET RINGKASAN BULANAN
  // ==========================================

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

              const SizedBox(width:5),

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
