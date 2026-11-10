// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// import 'history_event.dart';
// import 'history_state.dart';

// import '../../models/transaksi_item_model.dart';
// import '../../utils/transaksi_helper.dart';

// class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
//   final FirebaseFirestore _db = FirebaseFirestore.instance;

//   HistoryBloc() : super(const HistoryState()) {
//     on<FetchHistoryEvent>(_onFetchHistory);
//     on<ChangeAlurFilterEvent>(_onChangeAlurFilter);
//     on<SearchHistoryEvent>(_onSearchHistory);
//   }

//   Future<void> _onFetchHistory(
//     FetchHistoryEvent event,
//     Emitter<HistoryState> emit,
//   ) async {
//     emit(state.copyWith(isLoading: true, errorMessage: null));

//     try {
//       final results = await Future.wait([
//         _db
//             .collection('TRANSAKSI')
//             .where('USER_ID', isEqualTo: event.userId)
//             .get(),
//         _db
//             .collection('TRANSFER')
//             .where('USER_ID', isEqualTo: event.userId)
//             .get(),
//       ]);

//       debugPrint('USER ID: ${event.userId}');
//       debugPrint('JUMLAH TRANSAKSI: ${results[0].docs.length}');
//       debugPrint('JUMLAH TRANSFER: ${results[1].docs.length}');

//       for (var doc in results[0].docs) {
//         debugPrint('TRANSAKSI: ${doc.data()}');
//       }

//       for (var doc in results[1].docs) {
//         debugPrint('TRANSFER: ${doc.data()}');
//       }

//       final allDocuments = [...results[0].docs, ...results[1].docs];

//       // Urutkan berdasarkan tanggal terbaru
//       allDocuments.sort((a, b) {
//         final tanggalA = (a.data()['TANGGAL'] as Timestamp).toDate();
//         final tanggalB = (b.data()['TANGGAL'] as Timestamp).toDate();
//         return tanggalB.compareTo(tanggalA);
//       });

//       List<TransactionItemModel> tempList = [];

//       for (var doc in allDocuments) {
//         final data = doc.data();
//         final bool isTransfer = doc.reference.parent.id == 'TRANSFER';
//         final DateTime tanggal = (data['TANGGAL'] as Timestamp)
//             .toDate()
//             .toLocal();
//         final int nominal = (data['NOMINAL'] as num).toInt();
//         final String jam =
//             '${tanggal.hour.toString().padLeft(2, '0')}:${tanggal.minute.toString().padLeft(2, '0')} WIB';

//         if (isTransfer) {
//           // tempList.add(
//           //   TransactionItemModel(
//           //     title: data['KETERANGAN'] ?? 'Transfer',
//           //     category: 'Transfer',
//           //     wallet:
//           //         '${data['WALLET_ID_SUMBER']} → ${data['WALLET_ID_TUJUAN']}',
//           //     tanggal: tanggal,
//           //     time: jam,
//           //     amount: nominal,
//           //     alur: 'Transfer',
//           //     icon: Icons.swap_horiz,
//           //     iconColor: Colors.indigo,
//           //     iconBgColor: Colors.indigo.shade50,
//           //     status: 'Antar Akun',
//           //   ),
//           // );
//         } else {
//           final String alur = data['ALUR'].toString();
//           final String kategori = data['KATEGORI_ID'] ?? 'lainnya';

//           // tempList.add(
//           //   TransactionItemModel(
//           //     title: data['KETERANGAN'] ?? 'Transaksi',
//           //     category: kategori,
//           //     wallet: data['WALLET_ID'] ?? '-',
//           //     time: jam,
//           //     amount: nominal,
//           //     alur: alur == 'MASUK' ? 'Masuk' : 'Keluar',
//           //     tanggal: tanggal,
//           //     icon: _getIcon(kategori),
//           //     iconColor: _getIconColor(alur),
//           //     iconBgColor: _getIconBgColor(alur),
//           //     status: 'Selesai',
//           //   ),
//           // );
//         }
//       }
//       debugPrint('TOTAL DATA MAPPING: ${tempList.length}');

//       for (var item in tempList) {
//         debugPrint(
//           'TITLE: ${item.title} | '
//           'ALUR: ${item.alur} | '
//           'TANGGAL: ${item.tanggal}',
//         );
//       }
//       emit(state.copyWith(historyList: tempList, isLoading: false));
//       _applyFilterAndEmit(emit, state.selectedAlur, state.keyword);
//     } catch (e) {
//       emit(state.copyWith(errorMessage: e.toString(), isLoading: false));
//     }
//   }

//   void _onChangeAlurFilter(
//     ChangeAlurFilterEvent event,
//     Emitter<HistoryState> emit,
//   ) {
//     emit(state.copyWith(selectedAlur: event.selectedAlur));
//     _applyFilterAndEmit(emit, event.selectedAlur, state.keyword);
//   }

//   void _onSearchHistory(SearchHistoryEvent event, Emitter<HistoryState> emit) {
//     emit(state.copyWith(keyword: event.keyword));
//     _applyFilterAndEmit(emit, state.selectedAlur, event.keyword);
//   }

//   void _applyFilterAndEmit(
//     Emitter<HistoryState> emit,
//     int selectedAlur,
//     String keyword,
//   ) {
//     List<TransactionItemModel> results = state.historyList;

//     if (selectedAlur == 1) {
//       results = results
//           .where((item) => item.alur.toLowerCase() == 'keluar')
//           .toList();
//     } else if (selectedAlur == 2) {
//       results = results
//           .where((item) => item.alur.toLowerCase() == 'masuk')
//           .toList();
//     } else if (selectedAlur == 3) {
//       results = results
//           .where((item) => item.alur.toLowerCase() == 'transfer')
//           .toList();
//     }

//     if (keyword.isNotEmpty) {
//       final query = keyword.toLowerCase();
//       results = results.where((item) {
//         return item.title.toLowerCase().contains(query) ||
//             item.category.toLowerCase().contains(query) ||
//             item.wallet.toLowerCase().contains(query);
//       }).toList();
//     }

//     emit(state.copyWith(filteredData: results));
//   }

//   IconData _getIcon(String kategori) {
//     /* ... isi sesuai kode asli ... */
//     return Icons.wallet;
//   }

//   Color _getIconColor(String alur) =>
//       alur == 'MASUK' ? Colors.teal : Colors.red;
//   Color _getIconBgColor(String alur) =>
//       alur == 'MASUK' ? Colors.teal.shade50 : Colors.red.shade50;
// }
