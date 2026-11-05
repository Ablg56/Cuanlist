import 'package:flutter/material.dart';

import '../../utils/transaksi_helper.dart';
import '../../models/transaksi_item_model.dart';
import '../../palete/color_palet.dart';

class TransactionCardWidget extends StatelessWidget {
  final TransactionItemModel transaction;
  final VoidCallback? onTap;
  final bool isLast;
  final bool isFirst;

  const TransactionCardWidget({
    super.key,
    required this.transaction,
    this.onTap,
    required this.isLast,
    required this.isFirst,
  });

  @override
  Widget build(BuildContext context) {
    // Tentukan BorderRadius berdasarkan posisi
    BorderRadius borderRadius = BorderRadius.zero;
    if (isFirst && isLast) {
      borderRadius = BorderRadius.circular(16); // Jika hanya ada 1 item
    } else if (isFirst) {
      borderRadius = const BorderRadius.vertical(
        top: Radius.circular(16),
      ); // Atas kiri & atas kanan
    } else if (isLast) {
      borderRadius = const BorderRadius.vertical(
        bottom: Radius.circular(16),
      ); // Bawah kiri & bawah kanan
    }

    final isKeluar = transaction.alur == 'Keluar';

    // String formattedAmount = transaction.amount.toString().replaceAllMapped(
    //   RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    //   (Match m) => '${m[1]}.',
    // );
    String formattedAmount = TransactionHelper.formatRP(transaction.amount);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: ColorsPalet.borderUnfocuss, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        onTap: onTap,

        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: transaction.iconBgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(transaction.icon, color: transaction.iconColor, size: 22),
        ),

        title: Text(
          transaction.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.black,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${transaction.time}',
            style: TextStyle(fontSize: 11, color: ColorsPalet.textAbu, fontWeight: FontWeight.bold),
          ),
        ),

        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${isKeluar ? '-' : '+'}Rp $formattedAmount',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isKeluar ? Colors.red.shade700 : ColorsPalet.iconProfilGreen,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              transaction.status,
              style: TextStyle(fontSize: 11, color: ColorsPalet.textAbu,fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
