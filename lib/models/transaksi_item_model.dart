import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionItemModel {
  final String title; // Diambil dari KETERANGAN atau KATEGORI_NAMA
  final String category;
  final String wallet;
  final DateTime tanggal;
  final String time;
  final int amount;
  final String alur;
  final String type;
  final IconData icon;
  final Color iconColor;
  final String walletId;
  final Color iconBgColor;
  final String status;

  TransactionItemModel({
    required this.title,
    required this.category,
    required this.wallet,
    required this.tanggal,
    required this.time,
    required this.amount,
    required this.alur,
    required this.walletId,
    required this.type,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.status,
  });

  factory TransactionItemModel.fromMap(Map<String, dynamic> map) {
    DateTime parsedDate = DateTime.now();
    if (map['TANGGAL'] != null) {
      parsedDate = (map['TANGGAL'] as Timestamp).toDate();
    }

    final alurVal = map['ALUR'] ?? 'KELUAR';
    final isMasuk = alurVal == 'MASUK';

    return TransactionItemModel(
      title: map['KETERANGAN'] ?? map['KATEGORI_NAMA'] ?? 'Transaksi',
      category: map['KATEGORI_NAMA'] ?? 'Umum',
      wallet: map['WALLET_NAMA'] ?? '-',
      walletId: map['walletId']?.toString() ?? '',
      tanggal: parsedDate,
      time:
          "${parsedDate.hour.toString().padLeft(2, '0')}:${parsedDate.minute.toString().padLeft(2, '0')}",
      amount: map['NOMINAL'] ?? 0,
      alur: alurVal,
      type: alurVal.toLowerCase(),
      icon: isMasuk ? Icons.arrow_downward : Icons.arrow_upward,
      iconColor: isMasuk ? Colors.green.shade800 : Colors.red.shade700,
      iconBgColor: isMasuk ? const Color(0xFFF1F8F5) : const Color(0xFFF4F5FC),
      status: 'Berhasil',
    );
  }
}
