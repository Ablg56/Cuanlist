// abstract class HistoryEvent {}

// // Event untuk mengambil data awal / refresh
// class FetchHistoryEvent extends HistoryEvent {
//   final String userId;
//   FetchHistoryEvent(this.userId);
// }

// // Event untuk mengubah filter alur (Semua, Keluar, Masuk, Transfer)
// class ChangeAlurFilterEvent extends HistoryEvent {
//   final int selectedAlur;
//   ChangeAlurFilterEvent(this.selectedAlur);
// }

// // Event untuk pencarian kata kunci
// class SearchHistoryEvent extends HistoryEvent {
//   final String keyword;
//   SearchHistoryEvent(this.keyword);
// }