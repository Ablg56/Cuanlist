import 'package:flutter/material.dart';

import '../models/transaksi_item_model.dart';

class TransactionHelper {
  static String formatRP(int transaction) {
    final String formattedAmount = transaction.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return formattedAmount;
  }

  static Map<DateTime, List<TransactionItemModel>> groupByDate(
    List<TransactionItemModel> transactions,
  ) {
    // 1. Salin data agar data asli tidak berubah.
    final sortedTransactions = List<TransactionItemModel>.from(transactions);

    // 2. Urutkan transaksi berdasarkan tanggal terbaru.
    sortedTransactions.sort((a, b) => b.tanggal.compareTo(a.tanggal));

    // 3. Kelompokkan transaksi berdasarkan tanggal.
    final Map<DateTime, List<TransactionItemModel>> grouped = {};

    for (final transaction in sortedTransactions) {
      final tanggal = transaction.tanggal;

      final dateKey = DateTime(tanggal.year, tanggal.month, tanggal.day);

      grouped.putIfAbsent(dateKey, () => <TransactionItemModel>[]);

      grouped[dateKey]!.add(transaction);
    }

    // 4. Urutkan tanggal kelompok dari terbaru ke terlama.
    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    // 5. Kembalikan Map dengan urutan tanggal terbaru.
    return {for (final date in sortedDates) date: grouped[date]!};
  }

  static int totalMasuk(List<TransactionItemModel> transactions) {
    return transactions
        .where((t) => t.alur == 'Masuk')
        .fold<int>(0, (sum, t) => sum + t.amount);
  }

  static int totalKeluar(List<TransactionItemModel> transactions) {
    return transactions
        .where((t) => t.alur == 'Keluar')
        .fold<int>(0, (sum, t) => sum + t.amount);
  }

  static int totalKeseluruhan(List<TransactionItemModel> transactions) {
    return totalMasuk(transactions) - totalKeluar(transactions);
  }

  static Map<String, int> ringkasanBulanIni(
    List<TransactionItemModel> transactions,
  ) {
    final now = DateTime.now();

    final transaksiBulanIni = transactions.where((t) {
      return t.tanggal.year == now.year && t.tanggal.month == now.month;
    });

    final pemasukan = transaksiBulanIni
        .where((t) => t.alur.toUpperCase() == 'MASUK')
        .fold<int>(0, (sum, t) => sum + t.amount);

    final pengeluaran = transaksiBulanIni
        .where((t) => t.alur.toUpperCase() == 'KELUAR')
        .fold<int>(0, (sum, t) => sum + t.amount);

    return {
      'pemasukan': pemasukan,
      'pengeluaran': pengeluaran,
      'surplus': pemasukan - pengeluaran,
    };
  }

  static String formatTanggal(DateTime tanggal) {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final date = DateTime(tanggal.year, tanggal.month, tanggal.day);

    if (date == today) return 'Hari Ini';
    if (date == yesterday) return 'Kemarin';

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

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  // ==========================================
  // 3. ICON BERDASARKAN KATEGORI
  // ==========================================

  static IconData getIcon(String kategori) {
    switch (kategori.toLowerCase()) {
      case 'makanan':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'gaji':
        return Icons.account_balance_wallet;
      case 'belanja':
        return Icons.shopping_bag;
      case 'hiburan':
        return Icons.movie;
      case 'tagihan':
        return Icons.receipt_long;
      case 'kesehatan':
        return Icons.medical_services;
      default:
        return Icons.account_balance_wallet;
    }
  }

  // ==========================================
  // 4. WARNA ICON BERDASARKAN ALUR
  // ==========================================

  static Color getIconColor(String alur) {
    return alur.toUpperCase() == 'MASUK' ? Colors.teal : Colors.red;
  }

  // ==========================================
  // 5. WARNA BACKGROUND ICON BERDASARKAN ALUR
  // ==========================================

  static Color getIconBgColor(String alur) {
    return alur.toUpperCase() == 'MASUK'
        ? Colors.teal.shade50
        : Colors.red.shade50;
  }
}
