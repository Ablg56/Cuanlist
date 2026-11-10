// import '../../models/transaksi_item_model.dart';
// import '../../utils/transaksi_helper.dart';

// class HistoryState {
//   final List<TransactionItemModel> historyList;
//   final List<TransactionItemModel> filteredData;
//   final bool isLoading;
//   final String? errorMessage;
//   final int selectedAlur;
//   final String keyword;

//   const HistoryState({
//     this.historyList = const [],
//     this.filteredData = const [],
//     this.isLoading = false,
//     this.errorMessage,
//     this.selectedAlur = 0,
//     this.keyword = '',
//   });

//   HistoryState copyWith({
//     List<TransactionItemModel>? historyList,
//     List<TransactionItemModel>? filteredData,
//     bool? isLoading,
//     String? errorMessage,
//     int? selectedAlur,
//     String? keyword,
//   }) {
//     return HistoryState(
//       historyList: historyList ?? this.historyList,
//       filteredData: filteredData ?? this.filteredData,
//       isLoading: isLoading ?? this.isLoading,
//       errorMessage: errorMessage, // bisa null
//       selectedAlur: selectedAlur ?? this.selectedAlur,
//       keyword: keyword ?? this.keyword,
//     );
//   }
// }