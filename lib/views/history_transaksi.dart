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
            color: _isFocused ? ColorsPalet.primaryNavy : ColorsPalet.borderUnfocuss,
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

    return _buildGroupedTransactions(context, state.filteredData);
  }

  // PERULANGAN WIDGET KELOMPOK TANGGAL
  Widget _buildGroupedTransactions(
    BuildContext context,
    List<TransactionItemModel> data,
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
        itemCount: dates.length,
        itemBuilder: (context, index) {
          final tanggal = dates[index];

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
}
