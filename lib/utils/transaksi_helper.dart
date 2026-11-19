import 'package:flutter/material.dart';

import '../models.dart';

class TransactionHelper {
  static String formatRP(int transaction) {
    final String formattedAmount = transaction.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return formattedAmount;
  }

  static Map<DateTime, List<HistCuanTransaction>> groupByDate(
    List<HistCuanTransaction> transactions,
  ) {
    // 1. Salin data agar data asli tidak berubah.
    final sortedTransactions = List<HistCuanTransaction>.from(transactions);

    // 2. Urutkan transaksi berdasarkan tanggal terbaru.
    sortedTransactions.sort((a, b) => b.date.compareTo(a.date));

    // 3. Kelompokkan transaksi berdasarkan tanggal.
    final Map<DateTime, List<HistCuanTransaction>> grouped = {};

    for (final transaction in sortedTransactions) {
      final tanggal = transaction.date;

      final dateKey = DateTime(tanggal.year, tanggal.month, tanggal.day);

      grouped.putIfAbsent(dateKey, () => <HistCuanTransaction>[]);

      grouped[dateKey]!.add(transaction);
    }

    // 4. Urutkan tanggal kelompok dari terbaru ke terlama.
    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    // 5. Kembalikan Map dengan urutan tanggal terbaru.
    return {for (final date in sortedDates) date: grouped[date]!};
  }

  static int totalMasuk(List<HistCuanTransaction> transactions) {
    return transactions
        .where((t) => t.type == TxType.income)
        .fold<int>(0, (sum, t) => sum + t.amount);
  }

  static int totalKeluar(List<HistCuanTransaction> transactions) {
    return transactions
        .where((t) => t.type == TxType.expense)
        .fold<int>(0, (sum, t) => sum + t.amount);
  }

  static int totalKeseluruhan(
    List<HistCuanTransaction> transactions, {
    bool ignoreTransfer = false,
  }) {
    return transactions.fold<int>(0, (sum, t) {
      if (ignoreTransfer && t.isTransfer) {
        return sum;
      }

      return sum + t.signedAmount;
    });
  }

  static Map<String, int> ringkasanBulanIni(
    List<HistCuanTransaction> transactions,
  ) {
    final pemasukan = transactions
        .where((t) => t.type == TxType.income)
        .fold<int>(0, (sum, t) => sum + t.amount);

    final pengeluaran = transactions
        .where((t) => t.type == TxType.expense)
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

  static IconData getIcon(String kategori) {
    final n = kategori.toLowerCase().trim();
    if (n.contains('makan') || n.contains('minum')) {
      return Icons.restaurant;
    }
    if (n.contains('transport')) {
      return Icons.directions_car_outlined;
    }
    if (n.contains('belanja')) {
      return Icons.shopping_bag_outlined;
    }
    if (n.contains('tagihan') ||
        n.contains('utilitas') ||
        n.contains('listrik')) {
      return Icons.bolt;
    }
    if (n.contains('kesehatan')) {
      return Icons.medical_services_outlined;
    }
    if (n.contains('hibur')) {
      return Icons.movie_outlined;
    }
    if (n.contains('gaji') || n.contains('uang saku')) {
      return Icons.payments_outlined;
    }
    return Icons.sell_outlined;
  }

  static IconData getDompetIcon(String t) => switch (t) {
    WalletType.bank => Icons.account_balance,
    WalletType.ewallet => Icons.account_balance_wallet_outlined,
    _ => Icons.payments_outlined,
  };

  static Color getIconColor(String type) {
    if (type == TxType.income) {
      return Colors.teal;
    }

    if (type == TxType.transfer) {
      return Colors.orange.shade800;
    }

    return Colors.red;
  }

  // Warna background icon
  static Color getIconBgColor(String type) {
    if (type == TxType.income) {
      return Colors.teal.shade50;
    }

    if (type == TxType.transfer) {
      return Colors.orange.shade50;
    }

    return Colors.red.shade50;
  }
}
