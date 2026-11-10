import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';
import '../../utils/transaksi_helper.dart';
import 'transaction_card.dart';
import '../../models.dart';

class TransactionDateGroup extends StatelessWidget {
  final DateTime tanggal;
  final List<HistCuanTransaction> transactions;
  final Function(HistCuanTransaction)? onTransactionTap;
  final bool hideDailyTotal;
  final String walletId;

  const TransactionDateGroup({
    super.key,
    required this.tanggal,
    required this.transactions,
    this.onTransactionTap,
    this.hideDailyTotal = false,
    required this.walletId,
  });

  @override
  Widget build(BuildContext context) {
    final bool isAllWallet = walletId == '0';

    final total = TransactionHelper.totalKeseluruhan(
      transactions,
      ignoreTransfer: isAllWallet,
    );

    final isSurplus = total >= 0;
    final totalAmount = TransactionHelper.formatRP(total.abs());
    final String textAmount = hideDailyTotal
        ? ''
        : '${isSurplus ? '+' : '-'}Rp $totalAmount';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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

              if (!hideDailyTotal)
                Text(
                  textAmount,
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
            isFirst: index == 0,
            isLast: index == transactions.length - 1,
            onTap: () => onTransactionTap?.call(transaction),

            // Hanya sembunyikan tanda transfer pada semua dompet.
            hide: isAllWallet,
          );
        }),
      ],
    );
  }
}
