import 'package:flutter/material.dart';

class TransactionItemModel {
  final String title;
  final String category;
  final String wallet;
  final DateTime tanggal;
  final String time;
  final int amount;
  final String alur;
  final IconData icon;
  final Color iconColor;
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
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.status,
  });
}