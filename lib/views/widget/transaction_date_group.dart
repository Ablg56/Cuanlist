import '../../utils/transaksi_helper.dart';

import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';

import '../../models/transaksi_item_model.dart';
import '../../utils/transaksi_helper.dart';
import 'transaction_card.dart';

class TransactionDateGroup extends StatelessWidget {
  final DateTime tanggal;
  final List<TransactionItemModel> transactions;
  final Function(TransactionItemModel)? onTransactionTap;

  const TransactionDateGroup({
    super.key,
    required this.tanggal,
    required this.transactions,
    this.onTransactionTap,
  });

  @override
  Widget build(BuildContext context) {
    final totalAmount = TransactionHelper.formatRP(
      TransactionHelper.totalKeseluruhan(transactions),
    );
    final isSurplus = int.parse(totalAmount.replaceAll('.', '')) > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header tanggal.
        Padding(
          padding: const EdgeInsets.only(
            top: 18,
            bottom: 10,
            left: 5,
            right: 5,
          ),
          child: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                TransactionHelper.formatTanggal(tanggal),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${isSurplus ? '+' : '-'}Rp $totalAmount',
                style: TextStyle(
                  fontSize: 12,
                  color: isSurplus
                      ? ColorsPalet.iconProfilGreen
                      : ColorsPalet.danger,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        ...transactions.asMap().entries.map((entry) {
          final index = entry.key;
          final transaction = entry.value;

          return TransactionCardWidget(
            transaction: transaction,
            isFirst:
                index == 0, // Diperbaiki dari index == 1 menjadi index == 0
            isLast: index == transactions.length - 1,
            onTap: () => onTransactionTap?.call(transaction),
          );
        }),
      ],
    );
  }
}
