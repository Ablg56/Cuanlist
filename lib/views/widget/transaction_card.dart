import 'package:flutter/material.dart';

import '../../models.dart';
import '../../utils/transaksi_helper.dart';
import '../../palete/color_palet.dart';

class TransactionCardWidget extends StatelessWidget {
  final HistCuanTransaction transaction;
  final VoidCallback? onTap;
  final bool isLast;
  final bool hide;
  final bool isFirst;

  const TransactionCardWidget({
    super.key,
    required this.transaction,
    this.onTap,
    required this.isLast,
    required this.isFirst,
    required this.hide,
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = _getBorderRadius();

    // Deteksi tipe transaksi berdasarkan TxType.
    final bool isTransfer = transaction.type == TxType.transfer;

    final bool isKeluar =
        transaction.type == TxType.expense ||
        (isTransfer && transaction.direction == 'out');

    final bool isMasuk =
        transaction.type == TxType.income ||
        (isTransfer && transaction.direction == 'in');

    final String formattedAmount = TransactionHelper.formatRP(
      transaction.amount,
    );

    // Sembunyikan tanda hanya untuk transfer ketika semua dompet dipilih.
    final bool hideTransferSign = hide && isTransfer;

    final String nominalText =
        '${hideTransferSign
            ? ''
            : isKeluar
            ? '-'
            : '+'}Rp $formattedAmount';

    final Color amountColor = isTransfer
        ? Colors.orange.shade800
        : isKeluar
        ? Colors.red.shade700
        : isMasuk? ColorsPalet.iconProfilGreen:Colors.black;

    final Color iconColor = isTransfer
        ? Colors.orange.shade800
        : TransactionHelper.getIconColor(transaction.type);

    final Color iconBgColor = isTransfer
        ? const Color(0xFFFFF3CD)
        : TransactionHelper.getIconBgColor(transaction.type);

    final String statusText = isTransfer ? 'TRANSFER' : 'Berhasil';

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
          decoration: BoxDecoration(color: iconBgColor, shape: BoxShape.circle),
          child: Icon(
            isTransfer
                ? Icons.swap_horiz_rounded
                : TransactionHelper.getIcon(transaction.categoryName),
            color: iconColor,
            size: 22,
          ),
        ),

        title: Text(
          transaction.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.black,
          ),
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            transaction.time,
            style: TextStyle(
              fontSize: 11,
              color: ColorsPalet.textAbu,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              nominalText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: amountColor,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              statusText,
              style: TextStyle(
                fontSize: 11,
                color: isTransfer
                    ? Colors.orange.shade800
                    : ColorsPalet.textAbu,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  BorderRadius _getBorderRadius() {
    if (isFirst && isLast) {
      return BorderRadius.circular(16);
    }

    if (isFirst) {
      return const BorderRadius.vertical(top: Radius.circular(16));
    }

    if (isLast) {
      return const BorderRadius.vertical(bottom: Radius.circular(16));
    }

    return BorderRadius.zero;
  }
}
